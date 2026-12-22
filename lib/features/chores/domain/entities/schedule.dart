import 'package:equatable/equatable.dart';

/// When a chore comes up. All days and times here are local: a room lives in
/// one place, and «by 21:00» means its evening, also after the clocks change.
sealed class Schedule extends Equatable {
  const Schedule();
}

/// Has a day and a [deadline]; comes up by itself.
sealed class TimedSchedule extends Schedule {
  const TimedSchedule(this.deadline);

  /// The default: «by 21:00».
  static const evening = 21 * 60;

  /// Minutes since midnight.
  final int deadline;

  /// The same days with another [deadline].
  TimedSchedule by(int deadline);

  bool _isOn(DateTime day) => true;

  /// The first deadline that is still ahead of [from].
  DateTime first(DateTime from) {
    var day = 0;
    while (true) {
      final due = _at(from, day++);
      if (due.isAfter(from) && _isOn(due)) return due;
    }
  }

  /// The deadline after the one at [due], done at [doneAt]. A chore done
  /// late counts for the day it was done on, so it is not back at once.
  /// `null` when there is no next time.
  DateTime? next({required DateTime due, required DateTime doneAt});

  /// The deadline [days] after the day of [from].
  DateTime _at(DateTime from, int days) => DateTime(
    from.year,
    from.month,
    from.day + days,
    deadline ~/ 60,
    deadline % 60,
  );

  static DateTime _later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
}

final class Once extends TimedSchedule {
  const Once([super.deadline = TimedSchedule.evening]);

  @override
  Once by(int deadline) => Once(deadline);

  @override
  DateTime? next({required DateTime due, required DateTime doneAt}) => null;

  @override
  List<Object?> get props => [deadline];
}

final class EveryDays extends TimedSchedule {
  const EveryDays(this.days, [super.deadline = TimedSchedule.evening]);

  /// The security rules take 1 to this.
  static const maxDays = 60;

  final int days;

  @override
  EveryDays by(int deadline) => EveryDays(days, deadline);

  @override
  DateTime next({required DateTime due, required DateTime doneAt}) =>
      _at(TimedSchedule._later(due, doneAt), days);

  @override
  List<Object?> get props => [days, deadline];
}

final class Weekdays extends TimedSchedule {
  Weekdays(Iterable<int> days, [super.deadline = TimedSchedule.evening])
    : assert(days.isNotEmpty),
      days = ({...days}.toList()..sort());

  /// [DateTime.monday] to [DateTime.sunday], in order.
  final List<int> days;

  @override
  Weekdays by(int deadline) => Weekdays(days, deadline);

  @override
  bool _isOn(DateTime day) => days.contains(day.weekday);

  @override
  DateTime next({required DateTime due, required DateTime doneAt}) {
    final from = TimedSchedule._later(due, doneAt);
    var day = 1;
    while (!_isOn(_at(from, day))) {
      day++;
    }
    return _at(from, day);
  }

  @override
  List<Object?> get props => [days, deadline];
}

/// Sleeps until somebody presses «Треба!».
final class AsNeeded extends Schedule {
  const AsNeeded([this.within = TimeToDo.threeHours]);

  final TimeToDo within;

  /// The deadline when called for at [from].
  DateTime due(DateTime from) => switch (within) {
    TimeToDo.hour => from.add(const Duration(hours: 1)),
    TimeToDo.threeHours => from.add(const Duration(hours: 3)),
    TimeToDo.day => DateTime(from.year, from.month, from.day, 23, 59),
  };

  @override
  List<Object?> get props => [within];
}

/// The names are stored in Firestore: don't rename them.
enum TimeToDo { hour, threeHours, day }
