import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/choice_pill.dart';
import '../../../../core/ui/widgets/segments.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/schedule.dart';
import '../widgets/chore_text.dart';
import 'schedule_sheet.dart';

/// When a chore comes and until what time, or that it waits to be called for.
/// From Figma `v2-12` and `v2-53`.
class SchedulePicker extends StatefulWidget {
  const SchedulePicker({
    super.key,
    required this.schedule,
    required this.onChanged,
  });

  final Schedule schedule;
  final ValueChanged<Schedule> onChanged;

  @override
  State<SchedulePicker> createState() => _SchedulePickerState();
}

class _SchedulePickerState extends State<SchedulePicker> {
  static const _deadlines = [12 * 60, 18 * 60, TimedSchedule.evening];

  // What comes back when the user switches the mode there and back.
  TimedSchedule _timed = EveryDays(DateTime.daysPerWeek);
  var _asNeeded = const AsNeeded();

  void _remember() {
    switch (widget.schedule) {
      case final TimedSchedule timed:
        _timed = timed;
      case final AsNeeded asNeeded:
        _asNeeded = asNeeded;
    }
  }

  @override
  void initState() {
    super.initState();
    _remember();
  }

  @override
  void didUpdateWidget(SchedulePicker old) {
    super.didUpdateWidget(old);
    _remember();
  }

  Future<void> _pickDays(TimedSchedule schedule) async {
    final picked = await showScheduleSheet(context, schedule: schedule);
    if (picked != null && mounted) widget.onChanged(picked);
  }

  Future<void> _pickTime(TimedSchedule schedule) async {
    final minutes = schedule.deadline;
    final picked = await showTimePicker(
      context: context,
      helpText: LocaleKeys.choreForm_timeTitle.tr(),
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked != null && mounted) {
      widget.onChanged(schedule.by(picked.hour * 60 + picked.minute));
    }
  }

  @override
  Widget build(BuildContext context) {
    final schedule = widget.schedule;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          spacing: 8,
          children: [
            Text(
              LocaleKeys.choreForm_howOften.tr(),
              style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
            ),
            SizedBox(
              width: 206,
              child: Segments(
                options: {
                  false: LocaleKeys.choreForm_scheduled.tr(),
                  true: LocaleKeys.choreForm_asNeeded.tr(),
                },
                selected: schedule is AsNeeded,
                onSelect: (asNeeded) =>
                    widget.onChanged(asNeeded ? _asNeeded : _timed),
              ),
            ),
          ],
        ),
        ...switch (schedule) {
          final TimedSchedule timed => _timedOptions(timed),
          final AsNeeded asNeeded => _asNeededOptions(asNeeded),
        },
      ],
    );
  }

  List<Widget> _timedOptions(TimedSchedule schedule) {
    final deadline = schedule.deadline;
    final custom = switch (schedule) {
      Weekdays() => true,
      EveryDays(:final days) => days != 1 && days != 7,
      Once() => false,
    };
    return [
      _pills(
        {
          LocaleKeys.choreForm_once: (
            schedule is Once,
            () => widget.onChanged(Once(deadline)),
          ),
          LocaleKeys.choreForm_daily: (
            !custom && schedule == EveryDays(1, deadline),
            () => widget.onChanged(EveryDays(1, deadline)),
          ),
          LocaleKeys.choreForm_weekly: (
            !custom && schedule == EveryDays(7, deadline),
            () => widget.onChanged(EveryDays(7, deadline)),
          ),
        },
        [
          ChoicePill(
            label: custom
                ? '${ChoreText.capital(ChoreText.days(schedule))} ›'
                : LocaleKeys.choreForm_custom.tr(),
            selected: custom,
            onTap: () => unawaited(_pickDays(schedule)),
          ),
        ],
      ),
      _Hint(LocaleKeys.choreForm_customHint.tr()),
      Text(
        LocaleKeys.choreForm_byTime.tr(),
        style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
      ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final minutes in _deadlines)
            ChoicePill(
              label: ChoreText.by(minutes),
              selected: minutes == deadline,
              onTap: () => widget.onChanged(schedule.by(minutes)),
            ),
          ChoicePill(
            label: _deadlines.contains(deadline)
                ? LocaleKeys.choreForm_ownTime.tr()
                : ChoreText.by(deadline),
            selected: !_deadlines.contains(deadline),
            onTap: () => unawaited(_pickTime(schedule)),
          ),
        ],
      ),
    ];
  }

  List<Widget> _asNeededOptions(AsNeeded schedule) => [
    _Hint(LocaleKeys.choreForm_asleep.tr()),
    Text(
      LocaleKeys.choreForm_timeToDo.tr(),
      style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
    ),
    _pills({
      for (final (time, label) in [
        (TimeToDo.hour, LocaleKeys.choreForm_hour),
        (TimeToDo.threeHours, LocaleKeys.choreForm_threeHours),
        (TimeToDo.day, LocaleKeys.choreForm_day),
      ])
        label: (
          schedule.within == time,
          () => widget.onChanged(AsNeeded(time)),
        ),
    }),
  ];

  Widget _pills(
    Map<String, (bool selected, VoidCallback onTap)> options, [
    List<Widget> more = const [],
  ]) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final MapEntry(key: label, value: (selected, onTap))
          in options.entries)
        ChoicePill(label: label.tr(), selected: selected, onTap: onTap),
      ...more,
    ],
  );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTextStyles.caption.copyWith(
      fontSize: 11,
      color: context.colors.textSecondary,
    ),
  );
}
