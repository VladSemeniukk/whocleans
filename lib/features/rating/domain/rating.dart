import '../../chores/domain/entities/done_chore.dart';
import '../../room/domain/entities/room.dart';

class Score {
  const Score({required this.member, required this.points});

  final Member member;
  final int points;
}

/// The points of this week that count at [now], the most first. With equal points the one who
/// came to the room earlier is higher. Who left the room is not in it.
List<Score> ratingOf(List<Member> members, List<DoneChore> done, DateTime now) {
  final ids = [for (final member in members) member.id];
  final points = <String, int>{};
  for (final entry in done) {
    if (entry.status(now, ids) != DoneStatus.counted) continue;
    points[entry.by] = (points[entry.by] ?? 0) + entry.points;
  }
  final order = {for (final (i, member) in members.indexed) member.id: i};
  return [
    for (final member in members)
      Score(member: member, points: points[member.id] ?? 0),
  ]..sort((a, b) {
    final byPoints = b.points.compareTo(a.points);
    return byPoints != 0
        ? byPoints
        : order[a.member.id]!.compareTo(order[b.member.id]!);
  });
}
