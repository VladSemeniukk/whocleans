import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';

Chore _chore({
  List<String> queue = const [],
  int offset = 0,
  String? assigneeId,
  bool byWheel = false,
  Spin? spin,
}) => Chore(
  id: 'c$offset',
  title: 'Помити посуд',
  icon: ChoreIcon.dishes,
  points: 3,
  schedule: const EveryDays(1),
  createdBy: 'a',
  queue: queue,
  offset: offset,
  assigneeId: assigneeId,
  byWheel: byWheel,
  spin: spin,
  dueAt: _due,
);

final _due = DateTime.utc(2026, 12, 22, 19);

Spin _spin(String winner, {DateTime? dueAt}) => Spin(
  dueAt: dueAt ?? _due,
  among: const ['a', 'b', 'c'],
  winner: winner,
  by: 'a',
);

void main() {
  test('goes round: everyone does it once before anyone does it twice', () {
    const members = ['a', 'b', 'c'];
    final first = _chore();
    var chore = first;
    final turns = <String>[];
    for (var i = 0; i < 6; i++) {
      final turn = chore.turn(members)!;
      // The forecast agrees with what then happens.
      expect(first.turn(members, i), turn);
      turns.add(turn);
      chore = _chore(queue: chore.queueAfter(turn, members));
    }
    expect(turns.take(3).toSet(), members.toSet());
    expect(turns.skip(3), turns.take(3));
  });

  test('the chores of a room are shared from the start, evenly within one', () {
    for (final members in [
      ['a', 'b'],
      ['a', 'b', 'c'],
      ['a', 'b', 'c', 'd'],
    ]) {
      final count = <String, int>{};
      for (var offset = 0; offset < 12; offset++) {
        final turn = _chore(offset: offset).turn(members)!;
        count[turn] = (count[turn] ?? 0) + 1;
      }
      final share = 12 ~/ members.length;
      expect(count, hasLength(members.length));
      expect(
        count.values,
        everyElement(inInclusiveRange(share - 1, share + 1)),
      );
    }
  });

  test('who joins takes a share, not everything and not nothing', () {
    final turns = [
      for (var offset = 0; offset < 6; offset++)
        _chore(queue: ['b', 'a'], offset: offset).turn(['a', 'b', 'c']),
    ];
    expect(turns.where((id) => id == 'c'), hasLength(2));
  });

  test('who leaves is skipped, and the order of the rest stays', () {
    final chore = _chore(queue: ['b', 'c', 'a']);
    expect(chore.turn(['a', 'c']), 'c');
    expect(chore.order(['a', 'c']), ['c', 'a']);
    expect(chore.order(['a']), ['a']);
  });

  test('helping out does not free the one whose turn it is', () {
    final chore = _chore(queue: ['a', 'b', 'c']);
    expect(chore.queueAfter('b', ['a', 'b', 'c']), ['a', 'c', 'b']);
  });

  test('a fixed person does it always, and turns start when they leave', () {
    final chore = _chore(queue: ['a', 'b'], assigneeId: 'b');
    expect(chore.turn(['a', 'b']), 'b');
    expect(chore.turn(['a', 'b'], 1), 'b');
    expect(chore.turn(['a']), 'a');
  });

  group('the wheel', () {
    const members = ['a', 'b', 'c'];

    test('gives this time to the winner, and the turns go on after it', () {
      final chore = _chore(queue: ['a', 'b', 'c'], spin: _spin('b'));
      expect(chore.turn(members), 'b');
      // 'a' was first and still owes it.
      final after = _chore(queue: chore.queueAfter('b', members));
      for (var i = 0; i < 4; i++) {
        expect(chore.turn(members, i + 1), after.turn(members, i));
      }
      expect(after.turn(members), 'a');
    });

    test('wins over a fixed person, for this time only', () {
      final chore = _chore(assigneeId: 'c', spin: _spin('b'));
      expect(chore.turn(members), 'b');
      expect(chore.turn(members, 1), 'c');
    });

    test('is over with the deadline or when the winner leaves', () {
      final old = _spin('b', dueAt: _due.subtract(const Duration(days: 1)));
      expect(_chore(queue: ['a', 'b', 'c'], spin: old).turn(members), 'a');
      final chore = _chore(queue: ['a', 'b', 'c'], spin: _spin('b'));
      expect(chore.turn(['a', 'c']), 'a');
    });

    test('a chore for the wheel waits for it each time', () {
      final chore = _chore(queue: ['a', 'b', 'c'], byWheel: true);
      expect(chore.turn(members), isNull);
      final spun = _chore(byWheel: true, spin: _spin('b'));
      expect(spun.turn(members), 'b');
      expect(spun.turn(members, 1), isNull);
      // Alone there is nothing to spin.
      expect(chore.turn(['b']), 'b');
    });
  });
}
