import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/app_sheet.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../core/ui/widgets/segments.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/schedule.dart';
import '../widgets/chore_text.dart';

/// Figma `v2-51 Свій графік`: days of the week or every N days.
Future<TimedSchedule?> showScheduleSheet(
  BuildContext context, {
  required TimedSchedule schedule,
}) => showAppSheet<TimedSchedule>(
  context,
  builder: (_) => _ScheduleSheet(schedule),
);

class _ScheduleSheet extends StatefulWidget {
  const _ScheduleSheet(this.schedule);

  final TimedSchedule schedule;

  @override
  State<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends State<_ScheduleSheet> {
  late var _everyDays = switch (widget.schedule) {
    EveryDays(:final days) => days > 1 && days != 7,
    _ => false,
  };
  late var _days = switch (widget.schedule) {
    EveryDays(:final days) when days > 1 => days,
    _ => 2,
  };
  late final _weekdays = switch (widget.schedule) {
    Weekdays(:final days) => days.toSet(),
    _ => {DateTime.monday, DateTime.wednesday, DateTime.friday},
  };

  /// `null` until a day is chosen.
  TimedSchedule? get _schedule {
    final deadline = widget.schedule.deadline;
    if (_everyDays) return EveryDays(_days, deadline);
    return _weekdays.isEmpty ? null : Weekdays(_weekdays, deadline);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final schedule = _schedule;
    return AppSheet(
      spacing: 14,
      children: [
        Text(
          LocaleKeys.choreForm_custom.tr(),
          style: AppTextStyles.title.copyWith(fontSize: 28),
        ),
        Segments(
          options: {
            false: LocaleKeys.choreForm_weekdays.tr(),
            true: LocaleKeys.choreForm_everyNDays.tr(),
          },
          selected: _everyDays,
          onSelect: (value) => setState(() => _everyDays = value),
        ),
        if (_everyDays) _stepper(c) else _week(c),
        if (schedule != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: c.accentSecondaryFaint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              _summary(schedule),
              style: AppTextStyles.label.weight(FontWeight.w700),
            ),
          ),
        AppButton(
          label: LocaleKeys.common_done.tr(),
          onTap: schedule == null
              ? null
              : () => Navigator.of(context).pop(schedule),
        ),
      ],
    );
  }

  /// «Пн, Ср, Пт · до 21:00 · це ~13 разів на місяць».
  static String _summary(TimedSchedule schedule) {
    const month = 30.4;
    final times = switch (schedule) {
      Once() => 1,
      EveryDays(:final days) => (month / days).round().clamp(1, 31),
      Weekdays(:final days) => (days.length * month / 7).round(),
    };
    return LocaleKeys.schedule_timesAMonth.plural(
      times,
      args: [ChoreText.schedule(schedule), '$times'],
    );
  }

  Widget _week(AppColors c) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Row(
      spacing: 6,
      children: [
        for (var day = DateTime.monday; day <= DateTime.sunday; day++)
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              selected: _weekdays.contains(day),
              child: Pressable(
                onTap: () => setState(
                  () => _weekdays.contains(day)
                      ? _weekdays.remove(day)
                      : _weekdays.add(day),
                ),
                scale: 0.9,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _weekdays.contains(day) ? c.bgInverse : c.bgMuted,
                    ),
                    child: Text(
                      ChoreText.weekday(day),
                      style: AppTextStyles.label.copyWith(
                        color: _weekdays.contains(day)
                            ? c.textOnAccent
                            : c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _stepper(AppColors c) {
    Widget button(IconData icon, String label, int days) {
      final allowed = days >= 1 && days <= EveryDays.maxDays;
      return Semantics(
        container: true,
        button: true,
        label: label,
        child: Pressable(
          onTap: allowed ? () => setState(() => _days = days) : null,
          scale: 0.9,
          child: Opacity(
            opacity: allowed ? 1 : 0.4,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.bgMuted,
              ),
              child: Icon(icon, color: c.textPrimary),
            ),
          ),
        ),
      );
    }

    return Row(
      spacing: AppSpacing.s12,
      children: [
        button(
          Icons.remove_rounded,
          LocaleKeys.choreForm_fewer.tr(),
          _days - 1,
        ),
        Expanded(
          child: Text(
            ChoreText.capital(ChoreText.days(EveryDays(_days))),
            textAlign: TextAlign.center,
            style: AppTextStyles.heading,
          ),
        ),
        button(Icons.add_rounded, LocaleKeys.choreForm_more.tr(), _days + 1),
      ],
    );
  }
}
