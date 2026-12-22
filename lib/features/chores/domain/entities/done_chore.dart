import 'package:equatable/equatable.dart';

import 'chore.dart';

/// One time a chore was done. Keeps the title and the points it had then:
/// the chore may change or go.
class DoneChore extends Equatable {
  const DoneChore({
    required this.title,
    required this.icon,
    required this.points,
    required this.by,
    required this.at,
  });

  final String title;
  final ChoreIcon icon;
  final int points;
  final String by;
  final DateTime at;

  @override
  List<Object?> get props => [title, icon, points, by, at];
}

/// The points start over on Monday, at midnight on the phone.
DateTime weekStart(DateTime now) =>
    DateTime(now.year, now.month, now.day - (now.weekday - DateTime.monday));
