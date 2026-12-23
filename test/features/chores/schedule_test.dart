import 'package:flutter_test/flutter_test.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';

// 21 December 2026 is a Monday.
DateTime at(int day, [int hour = 21, int minute = 0]) =>
    DateTime(2026, 12, day, hour, minute);

void main() {
  test('starts today, or on the next fitting day once it is too late', () {
    expect(const EveryDays(2).first(at(21, 10)), at(21));
    expect(const EveryDays(2).first(at(21)), at(22));
    expect(Weekdays(const [1, 4]).first(at(21, 10)), at(21));
    expect(Weekdays(const [1, 4]).first(at(21, 22)), at(24));
    expect(Weekdays(const [1]).first(at(21, 22)), at(28));
  });

  test('every N days counts from the later of the deadline and the day', () {
    const schedule = EveryDays(3);
    expect(schedule.next(due: at(21), doneAt: at(21, 9)), at(24));
    // Late by two days.
    expect(schedule.next(due: at(21), doneAt: at(23, 9)), at(26));
    // Early by a day.
    expect(schedule.next(due: at(21), doneAt: at(20, 9)), at(24));
  });

  test('weekdays go to the next chosen day', () {
    final schedule = Weekdays(const [5, 1, 3], 12 * 60);
    expect(schedule.next(due: at(21, 12), doneAt: at(21, 9)), at(23, 12));
    expect(schedule.next(due: at(25, 12), doneAt: at(25, 9)), at(28, 12));
    // Monday's, done on Wednesday: that was Wednesday's too.
    expect(schedule.next(due: at(21, 12), doneAt: at(23, 9)), at(25, 12));
  });

  test('keeps the hour when the clocks change', () {
    // Passes in every time zone; Kyiv changes on 28 March 2027.
    expect(
      const EveryDays(
        1,
      ).next(due: DateTime(2027, 3, 27, 21), doneAt: DateTime(2027, 3, 27, 20)),
      DateTime(2027, 3, 28, 21),
    );
  });

  test('once has no next time', () {
    expect(const Once().next(due: at(21), doneAt: at(21, 9)), isNull);
  });

  test('a chore as needed sleeps until it is called for', () {
    const draft = ChoreDraft(
      title: 'Купити мило',
      icon: ChoreIcon.shopping,
      points: 1,
      schedule: AsNeeded(),
    );
    expect(draft.firstDue(at(21, 10)), isNull);
    expect(const AsNeeded().due(at(21, 10)), at(21, 13));
    expect(const AsNeeded(TimeToDo.day).due(at(21, 10)), at(21, 23, 59));
  });

  Chore chore({DateTime? due, DateTime? pausedUntil}) => Chore(
    id: 'c',
    title: 'Помити підлогу',
    icon: ChoreIcon.floor,
    points: 5,
    schedule: const EveryDays(7),
    createdBy: 'vlad',
    dueAt: due,
    pausedUntil: pausedUntil,
  );
  Chore edit(Chore chore, {Schedule? schedule, DateTime? pausedUntil}) =>
      chore.edited(
        title: chore.title,
        icon: chore.icon,
        points: 3,
        schedule: schedule ?? chore.schedule,
        assigneeId: null,
        byWheel: false,
        pausedUntil: pausedUntil,
        now: at(21, 10),
        myId: 'vlad',
        alone: false,
      );

  test('a change of the points keeps the deadline', () {
    expect(edit(chore(due: at(24))).dueAt, at(24));
  });

  test('a new schedule and a pause move the deadline', () {
    expect(
      edit(chore(due: at(24)), schedule: const EveryDays(1)).dueAt,
      at(21),
    );
    final paused = edit(chore(due: at(21)), pausedUntil: at(28, 0));
    expect(paused.dueAt, at(28));
    expect(edit(paused).dueAt, at(21));
  });
}
