import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/chores/domain/chore_board.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/done_chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/rating/domain/rating.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';

Member _member(String id) =>
    Member(id: id, name: id, pig: Pig.plain, joinedAt: DateTime.utc(2026, 12));

Chore _chore(String id, Schedule schedule, DateTime? due, List<String> queue) =>
    Chore(
      id: id,
      title: id,
      icon: ChoreIcon.other,
      points: 3,
      schedule: schedule,
      createdBy: 'a',
      // Stored in UTC.
      dueAt: due?.toUtc(),
      queue: queue,
    );

DoneChore _done(String by, int points, DateTime at) => DoneChore(
  id: '$by$at',
  week: '2026-12-21',
  title: 'x',
  icon: ChoreIcon.other,
  points: points,
  by: by,
  at: at.toUtc(),
);

void main() {
  // Wednesday noon.
  final now = DateTime(2026, 12, 23, 12);
  DateTime at(int day, [int hour = 21]) => DateTime(2026, 12, day, hour);

  final board = ChoreBoard(
    members: [_member('a'), _member('b')],
    myId: 'a',
    chores: [
      _chore('dishes', const EveryDays(1), at(23), ['a', 'b']),
      _chore('floor', Weekdays(const [2]), at(22), ['b', 'a']),
      _chore('plants', const EveryDays(3), at(23, 18), ['b', 'a']),
      _chore('windows', const EveryDays(30), at(26), ['a', 'b']),
      _chore('soap', const AsNeeded(), at(24, 1), ['b', 'a']),
      _chore('asleep', const AsNeeded(), null, ['b', 'a']),
    ],
    done: [
      _done('a', 5, at(21)),
      _done('b', 1, at(21)),
      _done('b', 3, at(23, 8)),
      _done('gone', 5, at(22)),
    ],
    now: now,
  );
  List<String> names(Iterable<Turn> turns) => [
    for (final turn in turns) '${turn.chore.id} ${turn.member?.id}',
  ];

  test('splits today into overdue, mine and the neighbours', () {
    expect(names(board.overdue), ['floor b']);
    expect(names(board.mine), ['dishes a']);
    // Called for in the evening, due after midnight: still today's.
    expect(names(board.neighbours), ['plants b', 'soap b']);
    expect(board.doneToday.single.points, 3);
  });

  test('foresees the turns of the coming days', () {
    expect(names(board.ahead(1)), ['dishes b']);
    expect(names(board.ahead(2)), ['dishes a']);
    expect(
      names(board.ahead(3)),
      ['plants a', 'dishes b', 'windows a']..sort(),
    );
  });

  test('tells what comes after today, each chore once', () {
    final next = names(board.next(9));
    expect(next.first, 'dishes b');
    expect({
      for (final name in next) name.split(' ').first,
    }, hasLength(next.length));
    expect(names(board.next(2)), next.take(2));
  });

  test('knows who does the most on each day of the week', () {
    expect(
      [for (final member in board.onDuty) member?.id],
      // On Tuesday only a neighbour who has left did something.
      ['a', null, 'b', 'b', 'a', anything, anything],
    );
  });

  test('the rating is the sum of the week, without those who left', () {
    final rating = ratingOf(board.members, board.done, now);
    expect(
      [for (final score in rating) (score.member.id, score.points)],
      [('a', 5), ('b', 4)],
    );
  });

  test('the week starts on Monday at midnight', () {
    expect(weekStart(now), DateTime(2026, 12, 21));
    expect(weekStart(DateTime(2026, 12, 27, 23, 59)), DateTime(2026, 12, 21));
    expect(weekStart(DateTime(2027)), DateTime(2026, 12, 28));
  });
}
