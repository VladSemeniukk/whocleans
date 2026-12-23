import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/done_chore.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/rating/domain/rating.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';

void main() {
  final now = DateTime.utc(2026, 1, 2);

  test('adds up the points; equal ones go by who came first', () {
    final members = [
      for (final id in ['a', 'b', 'c'])
        Member(id: id, name: id, pig: Pig.plain, joinedAt: DateTime.utc(2026)),
    ];
    final rating = ratingOf(members, [
      for (final (by, points) in [('c', 5), ('b', 3), ('gone', 5), ('b', 3)])
        DoneChore(
          id: '',
          week: '',
          title: '',
          icon: ChoreIcon.other,
          points: points,
          by: by,
          at: DateTime.utc(2026),
        ),
    ], now);
    expect(
      [for (final score in rating) (score.member.id, score.points)],
      [('b', 6), ('c', 5), ('a', 0)],
    );
    expect(ratingOf(members, [], now).first.member.id, 'a');
  });
}
