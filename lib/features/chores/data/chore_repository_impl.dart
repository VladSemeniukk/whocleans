import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firebase_call.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/chore_board.dart';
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

  DocumentReference<Map<String, dynamic>> _week(String roomId, String week) =>
      WeekDto.collection(_room(roomId)).doc(week);

  @override
  Stream<Result<List<Chore>>> watch(String roomId) => firebaseStream(
    ChoreDto.collection(_room(roomId))
        .orderBy('createdAt')
        .snapshots()
        .map(
          (chores) => _inOrder([
            for (final doc in chores.docs) ChoreDto.parse(doc.id, doc.data()),
          ]),
        ),
  );

  @override
  Stream<Result<List<DoneChore>>> watchDone(String roomId, DateTime monday) =>
      firebaseStream(
        _week(
          roomId,
          dayId(monday),
        ).snapshots().map((week) => WeekDto.parse(week.id, week.data())),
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
    final room = (await tx.get(_room(roomId))).data()!;
    tx.set(
      ChoreDto.collection(_room(roomId)).doc(),
      ChoreDto.create(
        draft,
        alone: _memberIds(room).length == 1,
        offset: offset,
        myId: myId,
        now: DateTime.now(),
      ),
    );
    return true;
  });

  @override
  Future<Result<void>> save({required String roomId, required Chore chore}) =>
      _transaction((tx) async {
        tx.update(_chore(roomId, chore.id), ChoreDto.edit(chore));
        return true;
      });

  @override
  Future<Result<void>> delete({required String roomId, required String id}) =>
      _transaction((tx) async {
        tx.delete(_chore(roomId, id));
        return true;
      });

  @override
  Future<Result<int>> complete({
    required String roomId,
    required Chore chore,
    required String userId,
  }) => _answer((tx) async {
    final now = DateTime.now();
    final ref = _chore(roomId, chore.id);
    final current = _parse(await tx.get(ref));
    // Somebody was faster: the chore is already waiting for its next time.
    if (current == null || current.dueAt != chore.dueAt) return null;
    final points = current.rewardAt(now);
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
          tally: current.tallyAt(now),
        ),
      );
    }
    tx.set(
      _week(roomId, dayId(weekStart(now))),
      WeekDto.add(current, userId: userId, points: points),
      SetOptions(merge: true),
    );
    return points;
  });

  @override
  Future<Result<void>> call({required String roomId, required Chore chore}) =>
      _transaction((tx) async {
        final ref = _chore(roomId, chore.id);
        final current = _parse(await tx.get(ref));
        final schedule = current?.schedule;
        if (schedule is! AsNeeded || current!.dueAt != null) return false;
        tx.update(ref, ChoreDto.call(schedule.due(DateTime.now())));
        return true;
      });

  @override
  Future<Result<Spin>> spin({
    required String roomId,
    required String id,
    required Spin spin,
  }) async {
    Future<Result<Spin?>> once() => firebaseCall(
      () => _db.runTransaction<Spin?>((tx) async {
        final ref = _chore(roomId, id);
        final current = _parse(await tx.get(ref));
        if (current == null || current.dueAt != spin.dueAt) return null;
        final room = (await tx.get(_room(roomId))).data()!;
        if (current.swapped(_memberIds(room)) != null) return null;
        final decided = current.decision(_memberIds(room));
        if (decided != null) return decided;
        tx.update(ref, ChoreDto.spin(spin));
        return spin;
      }, timeout: transactionTimeout),
    );
    var result = await once();
    // Of two spins at the same moment the rules may refuse the slower one
    // before its transaction starts over. Now it finds the result.
    if (result case Err(failure: ForbiddenFailure() || UnexpectedFailure())) {
      result = await once();
    }
    return switch (result) {
      Ok(value: final spin?) => Ok(spin),
      Ok() => const Err(ConflictFailure()),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void>> answerOffer({
    required String roomId,
    required Chore chore,
    required bool agree,
  }) => _transaction((tx) async {
    final ref = _chore(roomId, chore.id);
    final offer = _parse(await tx.get(ref))?.offer;
    // It is about the points on the screen, not about newer ones.
    if (offer == null || offer != chore.offer) return false;
    tx.update(ref, ChoreDto.answerOffer(points: agree ? offer.points : null));
    return true;
  });

  @override
  Future<Result<void>> askSwap({
    required String roomId,
    required Chore chore,
    required Swap swap,
  }) => _transaction((tx) async {
    final ref = _chore(roomId, chore.id);
    final current = _parse(await tx.get(ref));
    final members = _memberIds((await tx.get(_room(roomId))).data()!);
    if (current == null ||
        current.dueAt != swap.dueAt ||
        !members.contains(swap.to) ||
        !current.canGive(swap.from, members, DateTime.now())) {
      return false;
    }
    tx.update(ref, ChoreDto.swap(swap));
    return true;
  });

  @override
  Future<Result<void>> cancelSwap({
    required String roomId,
    required Chore chore,
  }) => _transaction((tx) async {
    final ref = _chore(roomId, chore.id);
    // Answered in the meantime.
    if (_parse(await tx.get(ref))?.swap != chore.swap) return false;
    tx.update(ref, ChoreDto.swap(null));
    return true;
  });

  @override
  Future<Result<void>> answerSwap({
    required String roomId,
    required SwapAsk ask,
    required bool agree,
  }) => _transaction((tx) async {
    final SwapAsk(:chore, :inReturn, :swap) = ask;
    final now = DateTime.now();
    final ref = _chore(roomId, chore.id);
    final current = _parse(await tx.get(ref));
    final members = _memberIds((await tx.get(_room(roomId))).data()!);
    if (current == null ||
        current.swap != swap ||
        current.dueAt != swap.dueAt ||
        !current.canGive(swap.from, members, now)) {
      return false;
    }
    if (agree && inReturn != null) {
      final other = _chore(roomId, inReturn.id);
      final taken = _parse(await tx.get(other));
      if (taken == null ||
          taken.dueAt != swap.inReturn!.dueAt ||
          !taken.canGive(swap.to, members, now)) {
        return false;
      }
      tx.update(
        other,
        ChoreDto.swap(
          Swap(
            dueAt: taken.dueAt!,
            from: swap.to,
            to: swap.from,
            inReturn: SwapReturn(choreId: chore.id, dueAt: swap.dueAt),
            status: SwapStatus.agreed,
          ),
        ),
      );
    }
    tx.update(ref, ChoreDto.answerSwap(agree: agree));
    return true;
  });

  @override
  Future<Result<void>> object({
    required String roomId,
    required DoneChore entry,
    required String userId,
    required String text,
  }) => _transaction((tx) async {
    final ref = _week(roomId, entry.week);
    if ((await _entry(tx, ref, entry))?.objection != null) return false;
    tx.update(ref, WeekDto.object(entry, userId: userId, text: text));
    return true;
  });

  @override
  Future<Result<void>> vote({
    required String roomId,
    required DoneChore entry,
    required String userId,
    required bool counts,
  }) => _transaction((tx) async {
    final ref = _week(roomId, entry.week);
    // Done again since, or another objection.
    if ((await _entry(tx, ref, entry))?.objection?.at != entry.objection?.at) {
      return false;
    }
    tx.update(ref, WeekDto.vote(entry, userId: userId, counts: counts));
    return true;
  });

  @override
  Future<Result<void>> redo({
    required String roomId,
    required DoneChore entry,
  }) => _transaction((tx) async {
    final ref = _week(roomId, entry.week);
    if ((await _entry(tx, ref, entry))?.objection == null) return false;
    tx.update(ref, WeekDto.redo(entry));
    return true;
  });

  /// [entry] as it is now.
  static Future<DoneChore?> _entry(
    Transaction tx,
    DocumentReference<Map<String, dynamic>> week,
    DoneChore entry,
  ) async => WeekDto.parse(
    entry.week,
    (await tx.get(week)).data(),
  ).where((it) => it.id == entry.id).firstOrNull;

  /// [body] gives `false` when somebody was faster and there is nothing to
  /// write.
  Future<Result<void>> _transaction(
    Future<bool> Function(Transaction tx) body,
  ) => _answer((tx) async => await body(tx) ? true : null);

  /// The same with something to tell; `null` when somebody was faster. [body]
  /// must not throw for that: on iOS the plugin loses exceptions of the body
  /// on the way back.
  Future<Result<T>> _answer<T extends Object>(
    Future<T?> Function(Transaction tx) body,
  ) async {
    final result = await firebaseCall(
      () => _db.runTransaction<T?>(body, timeout: transactionTimeout),
    );
    return switch (result) {
      Ok(value: final value?) => Ok(value),
      Ok() => const Err(ConflictFailure()),
      Err(:final failure) => Err(failure),
    };
  }

  /// The chores of a new room are all created at the same moment: their
  /// numbers keep the order of the list.
  static List<Chore> _inOrder(List<Chore> chores) {
    final created = {for (final (i, chore) in chores.indexed) chore.id: i};
    return chores..sort((a, b) {
      final byOffset = a.offset.compareTo(b.offset);
      return byOffset != 0
          ? byOffset
          : created[a.id]!.compareTo(created[b.id]!);
    });
  }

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
}
