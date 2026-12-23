import 'dart:async';
import 'dart:math';

import 'package:whocleans/core/result/failure.dart';
import 'package:whocleans/core/result/result.dart';
import 'package:whocleans/features/auth/domain/auth_repository.dart';
import 'package:whocleans/features/auth/domain/entities/auth_user.dart';
import 'package:whocleans/features/chores/domain/chore_repository.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/done_chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/profile/domain/entities/profile.dart';
import 'package:whocleans/features/profile/domain/profile_repository.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';
import 'package:whocleans/features/room/domain/entities/room_code.dart';
import 'package:whocleans/features/room/domain/room_repository.dart';

/// The backend in memory, for one phone. The repositories share it, as
/// the real ones share Firebase.
class FakeBackend {
  FakeBackend({
    this.user,
    this.profile,
    Room? room,
    List<Chore> chores = const [],
    List<DoneChore> done = const [],
  }) : rooms = {?room?.id: ?room},
       chores = [...chores],
       done = [...done];

  AuthUser? user;
  Profile? profile;

  /// Everything inside the room fails with it.
  Failure? failure;
  final Map<String, Room> rooms;

  /// Of the only room.
  final List<Chore> chores;
  final List<DoneChore> done;
  final _changes = StreamController<void>.broadcast(sync: true);

  late final AuthRepository auth = _FakeAuth(this);
  late final ProfileRepository profiles = _FakeProfiles(this);
  late final RoomRepository roomRepository = _FakeRooms(this);
  late final ChoreRepository choreRepository = _FakeChores(this);

  void changed() => _changes.add(null);

  Result<T> answer<T>(T value) => switch (failure) {
    null => Ok(value),
    final failure => Err(failure),
  };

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
      _backend.live(() => _backend.answer(_backend.rooms[roomId]!));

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
    required List<ChoreDraft> chores,
  }) async {
    _backend.chores.addAll([
      for (final (i, draft) in chores.indexed) _choreOf(draft, i, me.id),
    ]);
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

Chore _choreOf(ChoreDraft draft, int offset, String myId) => Chore(
  id: 'chore$offset',
  title: draft.title,
  icon: draft.icon,
  points: draft.points,
  schedule: draft.schedule,
  createdBy: myId,
  dueAt: draft.firstDue(DateTime.now()),
  offset: offset,
  assigneeId: draft.assigneeId,
  byWheel: draft.byWheel,
);

class _FakeChores implements ChoreRepository {
  _FakeChores(this._backend);

  final FakeBackend _backend;

  void _replace(String id, Chore? Function(Chore chore) change) {
    final i = _backend.chores.indexWhere((chore) => chore.id == id);
    final chore = change(_backend.chores.removeAt(i));
    if (chore != null) _backend.chores.insert(i, chore);
    _backend.changed();
  }

  @override
  Stream<Result<List<Chore>>> watch(String roomId) =>
      _backend.live(() => _backend.answer([..._backend.chores]));

  @override
  Stream<Result<List<DoneChore>>> watchDone(String roomId, DateTime monday) =>
      _backend.live(() => _backend.answer([..._backend.done]));

  @override
  Future<Result<void>> create({
    required String roomId,
    required ChoreDraft draft,
    required int offset,
    required String myId,
  }) async {
    _backend
      ..chores.add(_choreOf(draft, offset, myId))
      ..changed();
    return const Ok(null);
  }

  @override
  Future<Result<void>> save({
    required String roomId,
    required Chore chore,
  }) async {
    _replace(chore.id, (_) => chore);
    return const Ok(null);
  }

  @override
  Future<Result<void>> delete({
    required String roomId,
    required String id,
  }) async {
    _replace(id, (_) => null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> complete({
    required String roomId,
    required Chore chore,
    required String userId,
  }) async {
    final now = DateTime.now();
    final members = [
      for (final member in _backend.rooms[roomId]!.members) member.id,
    ];
    _backend.done.add(
      DoneChore(
        title: chore.title,
        icon: chore.icon,
        points: chore.points,
        by: userId,
        at: now.toUtc(),
      ),
    );
    _replace(
      chore.id,
      (chore) => chore.schedule is Once
          ? null
          : _with(
              chore,
              dueAt: chore.dueAfter(now),
              queue: chore.queueAfter(userId, members),
              lastDone: LastDone(by: userId, at: now.toUtc()),
            ),
    );
    return const Ok(null);
  }

  @override
  Future<Result<void>> call({
    required String roomId,
    required Chore chore,
  }) async {
    _replace(
      chore.id,
      (chore) => _with(
        chore,
        dueAt: (chore.schedule as AsNeeded).due(DateTime.now()),
        queue: chore.queue,
        lastDone: chore.lastDone,
      ),
    );
    return const Ok(null);
  }

  @override
  Future<Result<Spin>> spin({
    required String roomId,
    required String id,
    required Spin spin,
  }) async {
    _replace(
      id,
      (chore) => _with(
        chore,
        dueAt: chore.dueAt,
        queue: chore.queue,
        lastDone: chore.lastDone,
        spin: spin,
      ),
    );
    return Ok(spin);
  }

  Chore _with(
    Chore chore, {
    required DateTime? dueAt,
    required List<String> queue,
    required LastDone? lastDone,
    Spin? spin,
  }) => Chore(
    id: chore.id,
    title: chore.title,
    icon: chore.icon,
    points: chore.points,
    schedule: chore.schedule,
    createdBy: chore.createdBy,
    dueAt: dueAt,
    queue: queue,
    offset: chore.offset,
    assigneeId: chore.assigneeId,
    byWheel: chore.byWheel,
    spin: spin ?? chore.spin,
    pausedUntil: chore.pausedUntil,
    lastDone: lastDone,
  );
}
