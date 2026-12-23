import 'dart:async';
import 'dart:math';

import 'package:whocleans/core/result/failure.dart';
import 'package:whocleans/core/result/result.dart';
import 'package:whocleans/features/auth/domain/auth_repository.dart';
import 'package:whocleans/features/auth/domain/entities/auth_user.dart';
import 'package:whocleans/features/chores/domain/chore_board.dart';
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

Chore _choreOf(
  ChoreDraft draft,
  int offset,
  String myId, {
  bool alone = true,
}) => Chore(
  id: 'chore$offset',
  title: draft.title,
  icon: draft.icon,
  points: alone ? draft.points : 0,
  offer: alone ? null : PointsOffer(points: draft.points, by: myId),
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
      ..chores.add(
        _choreOf(
          draft,
          offset,
          myId,
          alone: _backend.rooms[roomId]!.members.length == 1,
        ),
      )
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
  Future<Result<int>> complete({
    required String roomId,
    required Chore chore,
    required String userId,
  }) async {
    final now = DateTime.now();
    final points = chore.rewardAt(now);
    final members = [
      for (final member in _backend.rooms[roomId]!.members) member.id,
    ];
    _backend.done.add(
      DoneChore(
        id: '${chore.id}_${chore.dueAt?.millisecondsSinceEpoch}',
        week: dayId(weekStart(now)),
        title: chore.title,
        icon: chore.icon,
        points: points,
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
              tally: chore.tallyAt(now),
            ),
    );
    return Ok(points);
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

  @override
  Future<Result<void>> answerOffer({
    required String roomId,
    required Chore chore,
    required bool agree,
  }) async {
    _replace(
      chore.id,
      (chore) => _with(
        chore,
        dueAt: chore.dueAt,
        queue: chore.queue,
        lastDone: chore.lastDone,
        answered: agree ? chore.offer!.points : chore.points,
      ),
    );
    return const Ok(null);
  }

  void _setSwap(String id, Swap? swap) => _replace(
    id,
    (chore) => _with(
      chore,
      dueAt: chore.dueAt,
      queue: chore.queue,
      lastDone: chore.lastDone,
      swap: () => swap,
    ),
  );

  @override
  Future<Result<void>> askSwap({
    required String roomId,
    required Chore chore,
    required Swap swap,
  }) async {
    _setSwap(chore.id, swap);
    return const Ok(null);
  }

  @override
  Future<Result<void>> cancelSwap({
    required String roomId,
    required Chore chore,
  }) async {
    _setSwap(chore.id, null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> answerSwap({
    required String roomId,
    required SwapAsk ask,
    required bool agree,
  }) async {
    final swap = ask.swap;
    _setSwap(
      ask.chore.id,
      Swap(
        dueAt: swap.dueAt,
        from: swap.from,
        to: swap.to,
        inReturn: swap.inReturn,
        status: agree ? SwapStatus.agreed : SwapStatus.refused,
      ),
    );
    if (ask.inReturn case final other? when agree) {
      _setSwap(
        other.id,
        Swap(
          dueAt: other.dueAt!,
          from: swap.to,
          to: swap.from,
          inReturn: SwapReturn(choreId: ask.chore.id, dueAt: swap.dueAt),
          status: SwapStatus.agreed,
        ),
      );
    }
    return const Ok(null);
  }

  Future<Result<void>> _changeEntry(
    DoneChore entry, {
    DateTime? at,
    Objection? objection,
  }) async {
    final i = _backend.done.indexWhere((it) => it.id == entry.id);
    _backend.done[i] = DoneChore(
      id: entry.id,
      week: entry.week,
      title: entry.title,
      icon: entry.icon,
      points: entry.points,
      by: entry.by,
      at: at ?? entry.at,
      objection: objection,
    );
    _backend.changed();
    return const Ok(null);
  }

  @override
  Future<Result<void>> object({
    required String roomId,
    required DoneChore entry,
    required String userId,
    required String text,
  }) => _changeEntry(
    entry,
    objection: Objection(
      by: userId,
      at: DateTime.now().toUtc(),
      text: text,
      votes: {userId: false},
    ),
  );

  @override
  Future<Result<void>> vote({
    required String roomId,
    required DoneChore entry,
    required String userId,
    required bool counts,
  }) => _changeEntry(
    entry,
    objection: Objection(
      by: entry.objection!.by,
      at: entry.objection!.at,
      text: entry.objection!.text,
      votes: {...entry.objection!.votes, userId: counts},
    ),
  );

  @override
  Future<Result<void>> redo({
    required String roomId,
    required DoneChore entry,
  }) => _changeEntry(entry, at: DateTime.now().toUtc());

  Chore _with(
    Chore chore, {
    required DateTime? dueAt,
    required List<String> queue,
    required LastDone? lastDone,
    Spin? spin,
    Tally? tally,
    int? answered,
    Swap? Function()? swap,
  }) => Chore(
    id: chore.id,
    title: chore.title,
    icon: chore.icon,
    points: answered ?? chore.points,
    schedule: chore.schedule,
    createdBy: chore.createdBy,
    dueAt: dueAt,
    queue: queue,
    offset: chore.offset,
    assigneeId: chore.assigneeId,
    byWheel: chore.byWheel,
    spin: spin ?? chore.spin,
    swap: swap == null ? chore.swap : swap(),
    pausedUntil: chore.pausedUntil,
    lastDone: lastDone,
    offer: answered == null ? chore.offer : null,
    tally: tally ?? chore.tally,
  );
}
