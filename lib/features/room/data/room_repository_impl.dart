import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firebase_call.dart';
import '../../../core/result/result.dart';
import '../../profile/domain/entities/profile.dart';
import '../domain/entities/room.dart';
import '../domain/entities/room_code.dart';
import '../domain/room_repository.dart';
import 'dto/room_dto.dart';

/// Every write touches the room and the user's profile together: the
/// security rules don't take one without the other.
class RoomRepositoryImpl implements RoomRepository {
  RoomRepositoryImpl(this._db, {Random? random})
    : _random = random ?? Random.secure();

  final FirebaseFirestore _db;
  final Random _random;

  DocumentReference<Map<String, dynamic>> _room(String id) =>
      _db.collection('rooms').doc(id);

  DocumentReference<Map<String, dynamic>> _code(RoomCode code) =>
      _db.collection('roomCodes').doc(code.value);

  DocumentReference<Map<String, dynamic>> _user(String id) =>
      _db.collection('users').doc(id);

  @override
  Stream<Result<Room>> watch(String roomId) => firebaseStream(
    _room(roomId).snapshots().where((doc) => doc.exists).map(_parse),
  );

  @override
  Future<Result<Room>> findByCode(RoomCode code) => firebaseCall(() async {
    // Not from the cache: a room there may be long gone.
    const server = GetOptions(source: Source.server);
    final roomId = (await _code(code).get(server)).data()?['roomId'];
    if (roomId is! String) throw _notFound;
    return _parse(await _room(roomId).get(server));
  });

  @override
  Future<Result<void>> create({required String name, required Profile me}) =>
      _transaction((tx) async {
        var code = RoomCode.random(_random);
        while ((await tx.get(_code(code))).exists) {
          code = RoomCode.random(_random);
        }
        final room = _db.collection('rooms').doc();
        tx
          ..set(room, RoomDto.create(name: name, code: code, me: me))
          ..set(_code(code), {'roomId': room.id})
          ..update(_user(me.id), {'roomId': room.id});
      });

  @override
  Future<Result<void>> join({required String roomId, required Profile me}) =>
      _transaction((tx) async {
        tx
          ..update(_room(roomId), {
            FieldPath(['members', me.id]): RoomDto.member(me),
          })
          ..update(_user(me.id), {'roomId': roomId});
      });

  @override
  Future<Result<void>> leave({
    required String roomId,
    required String userId,
  }) => _transaction((tx) async {
    final room = _parse(await tx.get(_room(roomId)));
    final ownerId = room.ownerWithout(userId);
    if (ownerId == null) {
      tx
        ..delete(_room(roomId))
        ..delete(_code(room.code));
    } else {
      tx.update(_room(roomId), {
        FieldPath(['members', userId]): FieldValue.delete(),
        FieldPath(const ['ownerId']): ownerId,
      });
    }
    tx.update(_user(userId), {'roomId': null});
  });

  Future<Result<void>> _transaction(
    Future<void> Function(Transaction tx) body,
  ) =>
      firebaseCall(() => _db.runTransaction(body, timeout: transactionTimeout));

  static Room _parse(DocumentSnapshot<Map<String, dynamic>> doc) =>
      switch (doc.data()) {
        null => throw _notFound,
        final data => RoomDto.parse(doc.id, data),
      };

  static final _notFound = FirebaseException(
    plugin: 'cloud_firestore',
    code: 'not-found',
  );
}
