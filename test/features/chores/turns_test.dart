import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';

Chore _chore({
  List<String> queue = const [],
  int offset = 0,
  String? assigneeId,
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
);

void main() {
  test('goes round: everyone does it once before anyone does it twice', () {
    const members = ['a', 'b', 'c'];
    final first = _chore();
    var chore = first;
    final turns = <String>[];
    for (var i = 0; i < 6; i++) {
      final turn = chore.turn(members);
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
        final turn = _chore(offset: offset).turn(members);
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
}
