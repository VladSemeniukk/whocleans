import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/choice_pill.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../widgets/chore_text.dart';

/// Until when a chore rests: never, a week, or a chosen day.
class PausePicker extends StatelessWidget {
  const PausePicker({
    super.key,
    required this.until,
    required this.now,
    required this.onChanged,
  });

  /// `null` without a pause.
  final DateTime? until;
  final DateTime now;
  final ValueChanged<DateTime?> onChanged;

  DateTime _day(int days) =>
      DateTime(now.year, now.month, now.day + days).toUtc();

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: until?.toLocal(),
      firstDate: _day(1).toLocal(),
      lastDate: _day(365).toLocal(),
    );
    if (picked != null) onChanged(picked.toUtc());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final week = _day(DateTime.daysPerWeek);
    final custom = until != null && until != week;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: c.bgBase,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                LocaleKeys.choreEdit_pause.tr(),
                style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
              ),
              Text(
                LocaleKeys.choreEdit_pauseDetails.tr(),
                style: AppTextStyles.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ChoicePill(
              label: LocaleKeys.choreEdit_noPause.tr(),
              selected: until == null,
              onTap: () => onChanged(null),
            ),
            ChoicePill(
              label: LocaleKeys.choreEdit_week.tr(),
              selected: until == week,
              onTap: () => onChanged(week),
            ),
            ChoicePill(
              label: custom
                  ? LocaleKeys.choreEdit_until.tr(
                      args: [ChoreText.date(context, until!)],
                    )
                  : LocaleKeys.choreEdit_untilDate.tr(),
              selected: custom,
              onTap: () => unawaited(_pickDate(context)),
            ),
          ],
        ),
      ],
    );
  }
}
