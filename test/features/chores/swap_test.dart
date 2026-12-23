import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/chores/domain/chore_board.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';

final _now = DateTime(2026, 12, 23, 12);
final _tonight = DateTime(2026, 12, 23, 21).toUtc();
final _tomorrow = DateTime(2026, 12, 24, 21).toUtc();

Chore _chore(
  String id, {
  List<String> queue = const ['a', 'b', 'c'],
  DateTime? dueAt,
  Swap? swap,
  Spin? spin,
}) => Chore(
  id: id,
  title: id,
  icon: ChoreIcon.dishes,
  points: 3,
  schedule: const EveryDays(1),
  createdBy: 'a',
  queue: queue,
  dueAt: dueAt ?? _tonight,
  swap: swap,
  spin: spin,
);

/// `a` asks `b`.
Swap _swap({
  SwapStatus status = SwapStatus.agreed,
  SwapReturn? inReturn,
  DateTime? dueAt,
}) => Swap(
  dueAt: dueAt ?? _tonight,
  from: 'a',
  to: 'b',
  inReturn: inReturn,
  status: status,
);

ChoreBoard _board(
  String myId,
  List<Chore> chores, {
  List<String> members = const ['a', 'b', 'c'],
  DateTime? now,
}) => ChoreBoard(
  members: [
    for (final id in members)
      Member(id: id, name: id, pig: Pig.plain, joinedAt: DateTime.utc(2026)),
  ],
  myId: myId,
  chores: chores,
  done: const [],
  now: now ?? _now,
);

void main() {
  const members = ['a', 'b', 'c'];
  final dishes = SwapReturn(choreId: 'dishes', dueAt: _tomorrow);

  group('whose turn it is', () {
    /// Whose turns the next ones are, if everybody does theirs.
    List<String?> turns(Chore chore) => [
      for (var i = 0; i < 5; i++) chore.turn(members, i),
    ];

    /// The same once the first one is done.
    List<String?> after(Chore chore) => [
      for (var i = 0; i < 4; i++)
        _chore(
          'x',
          queue: chore.queueAfter(chore.turn(members)!, members),
        ).turn(members, i),
    ];

    test('after a favour the next turn is again with who asked', () {
      final chore = _chore('trash', swap: _swap());
      expect(turns(chore), ['b', 'a', 'c', 'b', 'a']);
      expect(after(chore), turns(chore).skip(1));
    });

    test('after a swap for another chore the queue goes on', () {
      final chore = _chore('trash', swap: _swap(inReturn: dishes));
      expect(turns(chore), ['b', 'b', 'c', 'a', 'b']);
      expect(after(chore), turns(chore).skip(1));
    });

    test('it is about one deadline, and only after a yes', () {
      for (final swap in [
        _swap(dueAt: _tomorrow),
        _swap(status: SwapStatus.asked),
        _swap(status: SwapStatus.refused),
      ]) {
        expect(_chore('trash', swap: swap).turn(members), 'a');
      }
    });

    test('it is over when who took it leaves', () {
      expect(_chore('trash', swap: _swap()).turn(['a', 'c']), 'a');
    });

    test('who the wheel picked can ask too', () {
      final spin = Spin(dueAt: _tonight, among: members, winner: 'a', by: 'c');
      final chore = _chore(
        'trash',
        queue: ['c', 'a', 'b'],
        spin: spin,
        swap: _swap(),
      );
      expect(chore.turn(members), 'b');
      expect(_board('a', [chore]).today.single.spun, isFalse);
      expect(_board('a', [chore]).today.single.insteadOf!.id, 'a');
    });
  });

  group('the question', () {
    final trash = _chore(
      'trash',
      swap: _swap(status: SwapStatus.asked, inReturn: dishes),
    );
    final other = _chore('dishes', queue: ['b', 'a', 'c'], dueAt: _tomorrow);

    test('comes to the neighbour only, with both chores', () {
      final ask = _board('b', [trash, other]).swapAsks.single;
      expect(ask.chore, trash);
      expect(ask.inReturn, other);
      expect(_board('a', [trash, other]).swapAsks, isEmpty);
      expect(_board('c', [trash, other]).swapAsks, isEmpty);
      expect(_board('a', [trash, other]).asked(trash)!.id, 'b');
      expect(_board('c', [trash, other]).asked(trash), isNull);
    });

    test('goes when it cannot be answered any more', () {
      final late = _tonight.toLocal().add(const Duration(minutes: 1));
      expect(_board('b', [trash, other], now: late).swapAsks, isEmpty);
      // The other chore is gone, or is not theirs now.
      expect(_board('b', [trash]).swapAsks, isEmpty);
      for (final changed in [
        _chore('dishes', queue: ['c', 'b', 'a'], dueAt: _tomorrow),
        _chore('dishes', queue: ['b', 'a', 'c']),
      ]) {
        expect(_board('b', [trash, changed]).swapAsks, isEmpty);
        expect(_board('a', [trash, changed]).asked(trash), isNull);
      }
    });

    test('a refusal is for who asked, until the next deadline', () {
      final refused = _chore('trash', swap: _swap(status: SwapStatus.refused));
      expect(_board('a', [refused]).refused(refused)!.id, 'b');
      expect(_board('c', [refused]).refused(refused), isNull);
      expect(_board('a', [refused]).canSwap(_turn('a', refused)), isTrue);
    });
  });

  test('gives away only my own turn, in time and once', () {
    final mine = _chore('trash');
    expect(_board('a', [mine]).canSwap(_turn('a', mine)), isTrue);
    expect(_board('b', [mine]).canSwap(_turn('b', mine)), isFalse);
    final late = _tonight.toLocal().add(const Duration(minutes: 1));
    expect(_board('a', [mine], now: late).canSwap(_turn('a', mine)), isFalse);
    expect(
      _board('a', [mine], members: ['a']).canSwap(_turn('a', mine)),
      isFalse,
    );
    final taken = _chore('trash', swap: _swap());
    expect(_board('b', [taken]).canSwap(_turn('b', taken)), isFalse);
    // Only the nearest time: the next ones may still change.
    final board = _board('a', [_chore('trash')], members: members);
    expect(board.ahead(3).where(board.canSwap), isEmpty);
  });

  test('takes in return what is up to the neighbour this week', () {
    final board = _board('a', [
      _chore('trash'),
      _chore('floor', queue: ['b', 'a', 'c'], dueAt: _tomorrow),
      _chore('dishes', queue: ['b', 'a', 'c']),
      _chore('mine'),
      _chore('far', queue: ['b', 'a', 'c'], dueAt: DateTime.utc(2027)),
      _chore('taken', swap: _swap()),
    ]);
    expect(
      [
        for (final turn in board.returnsOf(
          board.member('b')!,
          chore: board.chores.first,
        ))
          turn.chore.id,
      ],
      ['dishes', 'floor'],
    );
    expect(board.busyOn(_tonight.toLocal(), board.member('b')!), 2);
    expect(board.busyOn(_tonight.toLocal(), board.member('c')!), 0);
  });

  test('the wheel leaves a chore that was taken over', () {
    expect(_board('a', [_chore('trash', swap: _swap())]).forWheel, isEmpty);
  });
}

Turn _turn(String me, Chore chore) =>
    Turn(chore: chore, due: chore.dueAt!.toLocal(), member: null);
