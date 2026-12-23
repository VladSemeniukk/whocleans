import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../gen/locale_keys.gen.dart';
import '../../../room/domain/entities/room.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/chore.dart';
import '../../domain/entities/schedule.dart';

/// How the chores tell their days and times.
abstract final class ChoreText {
  static String weekday(int day) => switch (day) {
    DateTime.monday => LocaleKeys.weekdays_d1,
    DateTime.tuesday => LocaleKeys.weekdays_d2,
    DateTime.wednesday => LocaleKeys.weekdays_d3,
    DateTime.thursday => LocaleKeys.weekdays_d4,
    DateTime.friday => LocaleKeys.weekdays_d5,
    DateTime.saturday => LocaleKeys.weekdays_d6,
    _ => LocaleKeys.weekdays_d7,
  }.tr();

  /// «щодня», «Пн, Чт».
  static String days(Schedule schedule) => switch (schedule) {
    Once() => LocaleKeys.schedule_once.tr(),
    EveryDays(days: 1) => LocaleKeys.schedule_daily.tr(),
    EveryDays(days: 7) => LocaleKeys.schedule_weekly.tr(),
    EveryDays(:final days) => LocaleKeys.schedule_everyDays.plural(days),
    Weekdays(:final days) => days.map(weekday).join(', '),
    AsNeeded() => LocaleKeys.schedule_asNeeded.tr(),
  };

  /// «Пн, Чт · до 21:00».
  static String schedule(Schedule schedule) => capital(switch (schedule) {
    TimedSchedule(:final deadline) => '${days(schedule)} · ${by(deadline)}',
    AsNeeded() => days(schedule),
  });

  /// «до 21:00», from the minutes since midnight.
  static String by(int minutes) =>
      LocaleKeys.due_by.tr(args: [_clock(minutes ~/ 60, minutes % 60)]);

  /// «21:00», local.
  static String clock(DateTime time) {
    final DateTime(:hour, :minute) = time.toLocal();
    return _clock(hour, minute);
  }

  static String _clock(int hour, int minute) =>
      '$hour:${'$minute'.padLeft(2, '0')}';

  /// «до 21:00», or «прострочено 2 год».
  static String due(Turn turn, DateTime now) {
    final late = now.difference(turn.due);
    if (late.isNegative) return dueBy(turn.due);
    return LocaleKeys.due_late.tr(
      args: [
        if (late.inHours == 0)
          LocaleKeys.due_minutes.tr(args: ['${late.inMinutes}'])
        else if (late.inDays == 0)
          LocaleKeys.due_hours.tr(args: ['${late.inHours}'])
        else
          LocaleKeys.due_days.tr(args: ['${late.inDays}']),
      ],
    );
  }

  /// «до 21:00», of the local [due].
  static String dueBy(DateTime due) => by(due.hour * 60 + due.minute);

  /// «1 год 20 хв», for less than a day.
  static String left(Duration time) => [
    if (time.inHours > 0) LocaleKeys.due_hours.tr(args: ['${time.inHours}']),
    if (time.inMinutes % 60 case final minutes
        when minutes > 0 || time.inHours == 0)
      LocaleKeys.due_minutes.tr(args: ['$minutes']),
  ].join(' ');

  /// «сьогодні», «завтра», «Пт», of the local [due]. For the week from [now].
  static String near(DateTime due, DateTime now) =>
      due.isBefore(DateTime(now.year, now.month, now.day + 1))
      ? LocaleKeys.due_today.tr()
      : day(due, now);

  /// «завтра», «Пт». For the week after [now].
  static String day(DateTime day, DateTime now) =>
      day.isBefore(DateTime(now.year, now.month, now.day + 2))
      ? LocaleKeys.due_tomorrow.tr()
      : weekday(day.weekday);

  /// «Ти», «Назар», or «Колесо вирішить».
  static String who(Turn turn, String myId) => switch (turn.member) {
    null => LocaleKeys.wheel_decides.tr(),
    final member when member.id == myId => LocaleKeys.chores_you.tr(),
    final member => member.name,
  };

  /// «Назар пропонує +5 замість +3».
  static String offer(Chore chore, ChoreBoard board) {
    final offer = chore.offer!;
    final name = board.member(offer.by)?.name ?? LocaleKeys.fair_offerGone.tr();
    return chore.isUnpaid
        ? LocaleKeys.fair_offerNew.tr(args: [name, '${offer.points}'])
        : LocaleKeys.fair_offerMore.tr(
            args: [name, '${offer.points}', '${chore.points}'],
          );
  }

  /// «замість: Влад», or what the neighbour the user has asked says.
  static String? swap(Turn turn, ChoreBoard board) => switch ((
    turn.insteadOf,
    board.asked(turn.chore),
    board.refused(turn.chore),
  )) {
    (final from?, _, _) => LocaleKeys.swap_insteadOf.tr(args: [from.name]),
    (_, final asked?, _) => LocaleKeys.swap_waiting.tr(args: [asked.name]),
    (_, _, final refused?) when board.canSwap(turn) =>
      LocaleKeys.swap_refused.tr(args: [refused.name]),
    _ => null,
  };

  /// Why doing [chore] now gives nothing, if so.
  static String? unpaid(Chore chore, DateTime now) => chore.rewardAt(now) > 0
      ? null
      : (chore.isUnpaid
                ? LocaleKeys.fair_willUnpaid
                : LocaleKeys.fair_willLimit)
            .tr();

  static String names(Iterable<Member> members) =>
      members.map((member) => member.name).join(', ');

  /// «сьогодні», «учора», «12 днів тому».
  static String ago(DateTime at, DateTime now) {
    final day = at.toLocal();
    final days = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    return switch (days) {
      <= 0 => LocaleKeys.due_today.tr(),
      1 => LocaleKeys.due_yesterday.tr(),
      _ => LocaleKeys.due_daysAgo.plural(days),
    };
  }

  /// «29 груд.»
  static String date(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(context).formatShortMonthDay(date.toLocal());

  static String icon(ChoreIcon icon) => switch (icon) {
    ChoreIcon.trash => LocaleKeys.choreIcons_trash,
    ChoreIcon.dishes => LocaleKeys.choreIcons_dishes,
    ChoreIcon.floor => LocaleKeys.choreIcons_floor,
    ChoreIcon.vacuum => LocaleKeys.choreIcons_vacuum,
    ChoreIcon.windows => LocaleKeys.choreIcons_windows,
    ChoreIcon.bathroom => LocaleKeys.choreIcons_bathroom,
    ChoreIcon.stove => LocaleKeys.choreIcons_stove,
    ChoreIcon.plants => LocaleKeys.choreIcons_plants,
    ChoreIcon.laundry => LocaleKeys.choreIcons_laundry,
    ChoreIcon.shopping => LocaleKeys.choreIcons_shopping,
    ChoreIcon.pet => LocaleKeys.choreIcons_pet,
    ChoreIcon.other => LocaleKeys.choreIcons_star,
  }.tr();

  static String difficulty(int points) => switch (points) {
    0 => LocaleKeys.fair_noPoints,
    1 => LocaleKeys.choreForm_easy,
    3 => LocaleKeys.choreForm_medium,
    _ => LocaleKeys.choreForm_hard,
  }.tr();

  static String capital(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}
