import 'package:equatable/equatable.dart';

import 'chore.dart';

enum DoneStatus {
  /// The neighbours can still object.
  waiting,

  /// Somebody did, and the room votes.
  disputed,

  /// The points are there.
  counted,

  /// To be done again; until then it gives nothing.
  rejected,
}

/// A neighbour does not agree that a chore is done.
class Objection extends Equatable {
  const Objection({
    required this.by,
    required this.at,
    required this.text,
    required this.votes,
  });

  /// The same limit is in the security rules.
  static const maxText = 100;

  final String by;
  final DateTime at;

  /// May be empty.
  final String text;

  /// By neighbour: `true` to count it, `false` to do it again. The one who
  /// objects is in it from the start.
  final Map<String, bool> votes;

  DateTime get closesAt => at.add(DoneChore.window);

  @override
  List<Object?> get props => [by, at, text, votes];
}

/// One time a chore was done. Keeps the title and the points it had then:
/// the chore may change or go.
class DoneChore extends Equatable {
  const DoneChore({
    required this.id,
    required this.week,
    required this.title,
    required this.icon,
    required this.points,
    required this.by,
    required this.at,
    this.objection,
  });

  /// For an objection, and then for the votes.
  static const window = Duration(hours: 3);

  /// Of the entry in its week.
  final String id;

  /// The Monday of the week it counts for, see [dayId].
  final String week;
  final String title;
  final ChoreIcon icon;
  final int points;
  final String by;
  final DateTime at;
  final Objection? objection;

  /// When the points come if nobody objects.
  DateTime get countsAt => at.add(window);

  /// Nobody writes the result down: every phone gets the same one from the
  /// votes of the [members] and the time.
  ///
  /// Everybody has one voice, also the one who did it. So of two people one
  /// says yes and one no, and equal votes count it: nobody can take the
  /// points of a neighbour alone. Silence is not a voice.
  DoneStatus status(DateTime now, List<String> members) {
    // Nobody to ask, or nothing to ask about.
    if (points == 0 || !members.any((id) => id != by)) {
      return DoneStatus.counted;
    }
    final objection = this.objection;
    if (objection == null) {
      return now.isBefore(countsAt) ? DoneStatus.waiting : DoneStatus.counted;
    }
    final votes = [for (final id in members) ?objection.votes[id]];
    final count = votes.where((vote) => vote).length;
    final redo = votes.length - count;
    final silent = members.length - votes.length;
    if (redo > count + silent) return DoneStatus.rejected;
    if (count >= redo + silent) return DoneStatus.counted;
    if (now.isBefore(objection.closesAt)) return DoneStatus.disputed;
    return redo > count ? DoneStatus.rejected : DoneStatus.counted;
  }

  @override
  List<Object?> get props => [id, week, title, icon, points, by, at, objection];
}

/// The points start over on Monday, at midnight on the phone.
DateTime weekStart(DateTime now) =>
    DateTime(now.year, now.month, now.day - (now.weekday - DateTime.monday));
