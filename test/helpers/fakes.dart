import 'dart:async';
import 'dart:math';

import 'package:whocleans/core/result/failure.dart';
import 'package:whocleans/core/result/result.dart';
import 'package:whocleans/features/auth/domain/auth_repository.dart';
import 'package:whocleans/features/auth/domain/entities/auth_user.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/profile/domain/entities/profile.dart';
import 'package:whocleans/features/profile/domain/profile_repository.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';
import 'package:whocleans/features/room/domain/entities/room_code.dart';
import 'package:whocleans/features/room/domain/room_repository.dart';

/// The backend in memory, for one phone. The three repositories share it,
/// as the real ones share Firebase.
class FakeBackend {
  FakeBackend({this.user, this.profile, Room? room})
    : rooms = {?room?.id: ?room};

  AuthUser? user;
  Profile? profile;
  final Map<String, Room> rooms;
  final _changes = StreamController<void>.broadcast(sync: true);

  late final AuthRepository auth = _FakeAuth(this);
  late final ProfileRepository profiles = _FakeProfiles(this);
  late final RoomRepository roomRepository = _FakeRooms(this);

  void changed() => _changes.add(null);

  Stream<T> live<T>(T Function() read) => Stream.multi((controller) {
    controller.add(read());
    final subscription = _changes.stream.listen((_) => controller.add(read()));
    controller.onCancel = subscription.cancel;
  }).distinct().cast<T>();

  void setRoom(Profile me, String? roomId) {
    profile = Profile(id: me.id, name: me.name, pig: me.pig, roomId: roomId);
    changed();
  }
}

Member memberOf(Profile profile, {int day = 1}) => Member(
  id: profile.id,
  name: profile.name,
  pig: profile.pig,
  joinedAt: DateTime.utc(2026, 12, day),
);

class _FakeAuth implements AuthRepository {
  _FakeAuth(this._backend);

  final FakeBackend _backend;

  @override
  Stream<AuthUser?> watchUser() => _backend.live(() => _backend.user);

  @override
  Future<Result<bool>> signInWithGoogle() async {
    _backend
      ..user = const AuthUser(id: 'vlad', displayName: 'Влад Семенюк')
      ..changed();
    return const Ok(true);
  }

  @override
  Future<Result<void>> signOut() async {
    _backend
      ..user = null
      ..changed();
    return const Ok(null);
  }
}

class _FakeProfiles implements ProfileRepository {
  _FakeProfiles(this._backend);

  final FakeBackend _backend;

  @override
  Stream<Result<Profile?>> watch(String userId) =>
      _backend.live(() => Ok(_backend.profile));

  @override
  Future<Result<void>> create({
    required String userId,
    required String name,
    required Pig pig,
  }) async {
    _backend
      ..profile = Profile(id: userId, name: name, pig: pig)
      ..changed();
    return const Ok(null);
  }
}

class _FakeRooms implements RoomRepository {
  _FakeRooms(this._backend);

  final FakeBackend _backend;

  @override
  Stream<Result<Room>> watch(String roomId) =>
      _backend.live(() => Ok(_backend.rooms[roomId]!));

  @override
  Future<Result<Room>> findByCode(RoomCode code) async {
    final room = _backend.rooms.values
        .where((room) => room.code == code)
        .firstOrNull;
    return room == null ? const Err(NotFoundFailure()) : Ok(room);
  }

  @override
  Future<Result<void>> create({
    required String name,
    required Profile me,
  }) async {
    _backend.rooms['new'] = Room(
      id: 'new',
      name: name,
      code: RoomCode.random(Random(1)),
      ownerId: me.id,
      members: [memberOf(me)],
    );
    _backend.setRoom(me, 'new');
    return const Ok(null);
  }

  @override
  Future<Result<void>> join({
    required String roomId,
    required Profile me,
  }) async {
    final room = _backend.rooms[roomId]!;
    _backend.rooms[roomId] = Room(
      id: room.id,
      name: room.name,
      code: room.code,
      ownerId: room.ownerId,
      members: [...room.members, memberOf(me, day: 20)],
    );
    _backend.setRoom(me, roomId);
    return const Ok(null);
  }

  @override
  Future<Result<void>> leave({
    required String roomId,
    required String userId,
  }) async {
    _backend.setRoom(_backend.profile!, null);
    return const Ok(null);
  }
}
