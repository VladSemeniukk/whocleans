import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firebase_call.dart';
import '../../../core/result/result.dart';
import '../domain/chore_repository.dart';
import '../domain/entities/chore.dart';
import '../domain/entities/done_chore.dart';
import '../domain/entities/schedule.dart';
import 'dto/chore_dto.dart';
import 'dto/week_dto.dart';

class ChoreRepositoryImpl implements ChoreRepository {
  ChoreRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _room(String id) =>
      _db.collection('rooms').doc(id);

  DocumentReference<Map<String, dynamic>> _chore(String roomId, String id) =>
      ChoreDto.collection(_room(roomId)).doc(id);

  @override
  Stream<Result<List<Chore>>> watch(String roomId) => firebaseStream(
    ChoreDto.collection(_room(roomId))
        .orderBy('createdAt')
        .snapshots()
        .map(
          (chores) => [
            for (final doc in chores.docs) ChoreDto.parse(doc.id, doc.data()),
          ],
        ),
  );

  @override
  Stream<Result<List<DoneChore>>> watchDone(String roomId, DateTime monday) =>
      firebaseStream(
        WeekDto.collection(_room(roomId))
            .doc(WeekDto.id(monday))
            .snapshots()
            .map((week) => WeekDto.parse(week.data())),
      );

  // Each write below is a transaction, also with one document in it: without
  // the network it fails instead of waiting for one.

  @override
  Future<Result<void>> create({
    required String roomId,
    required ChoreDraft draft,
    required int offset,
    required String myId,
  }) => _transaction((tx) async {
    tx.set(
      ChoreDto.collection(_room(roomId)).doc(),
      ChoreDto.create(draft, offset: offset, myId: myId, now: DateTime.now()),
    );
  });

  @override
  Future<Result<void>> save({required String roomId, required Chore chore}) =>
      _transaction((tx) async {
        tx.update(_chore(roomId, chore.id), ChoreDto.edit(chore));
      });

  @override
  Future<Result<void>> delete({required String roomId, required String id}) =>
      _transaction((tx) async {
        tx.delete(_chore(roomId, id));
      });

  @override
  Future<Result<void>> complete({
    required String roomId,
    required Chore chore,
    required String userId,
  }) => _transaction((tx) async {
    final now = DateTime.now();
    final ref = _chore(roomId, chore.id);
    final current = _parse(await tx.get(ref));
    // Somebody was faster: the chore is already waiting for its next time.
    if (current == null || current.dueAt != chore.dueAt) throw _conflict;
    final room = (await tx.get(_room(roomId))).data()!;
    if (current.schedule is Once) {
      tx.delete(ref);
    } else {
      tx.update(
        ref,
        ChoreDto.complete(
          userId: userId,
          queue: current.queueAfter(userId, _memberIds(room)),
          dueAt: current.dueAfter(now),
        ),
      );
    }
    tx.set(
      WeekDto.collection(_room(roomId)).doc(WeekDto.id(weekStart(now))),
      WeekDto.add(current, userId: userId),
      SetOptions(merge: true),
    );
  });

  @override
  Future<Result<void>> call({required String roomId, required Chore chore}) =>
      _transaction((tx) async {
        final ref = _chore(roomId, chore.id);
        final current = _parse(await tx.get(ref));
        final schedule = current?.schedule;
        if (schedule is! AsNeeded || current!.dueAt != null) throw _conflict;
        tx.update(ref, ChoreDto.call(schedule.due(DateTime.now())));
      });

  Future<Result<void>> _transaction(
    Future<void> Function(Transaction tx) body,
  ) =>
      firebaseCall(() => _db.runTransaction(body, timeout: transactionTimeout));

  static Chore? _parse(DocumentSnapshot<Map<String, dynamic>> doc) =>
      switch (doc.data()) {
        null => null,
        final data => ChoreDto.parse(doc.id, data),
      };

  /// In the order they came, as [Chore.order] needs them.
  static List<String> _memberIds(Map<String, Object?> room) {
    final members = room['members']! as Map<String, Object?>;
    DateTime joined(String id) =>
        ((members[id]! as Map<String, Object?>)['joinedAt']! as Timestamp)
            .toDate();
    return members.keys.toList()
      ..sort((a, b) => joined(a).compareTo(joined(b)));
  }

  static final _conflict = FirebaseException(
    plugin: 'cloud_firestore',
    code: 'aborted',
  );
}
