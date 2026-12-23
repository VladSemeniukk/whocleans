import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../chores/domain/chore_board.dart';
import '../../../chores/presentation/widgets/chore_text.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../../room/domain/entities/room.dart';

/// Figma `Хто коли чергує`: who does the most on each day of this week.
class DutyWeek extends StatelessWidget {
  const DutyWeek(this.board, {super.key});

  final ChoreBoard board;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.15,
    child: Row(
      spacing: 6,
      children: [
        for (final (i, member) in board.onDuty.indexed)
          Expanded(
            child: _Day(
              weekday: i + 1,
              member: member,
              me: member?.id == board.myId,
              today: i + 1 == board.now.weekday,
            ),
          ),
      ],
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.weekday,
    required this.member,
    required this.me,
    required this.today,
  });

  final int weekday;

  /// `null` on a day without chores.
  final Member? member;
  final bool me;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = today ? c.textOnAccent : c.textPrimary;
    return MergeSemantics(
      child: Container(
        height: 100,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        decoration: BoxDecoration(
          color: today ? c.bgInverse : c.bgSurface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: today ? c.bgInverse : c.borderDefault,
            width: 1.5,
          ),
        ),
        child: Column(
          spacing: 3,
          children: [
            Text(
              ChoreText.weekday(weekday),
              style: AppTextStyles.tab
                  .weight(FontWeight.w800)
                  .copyWith(color: today ? color : c.textSecondary),
            ),
            if (member case final member?) ...[
              PigAvatar(member.pig, size: 32),
              Text(
                me ? LocaleKeys.chores_you.tr() : member.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tab.copyWith(fontSize: 9, color: color),
              ),
            ] else
              Expanded(
                child: Center(
                  child: Opacity(
                    opacity: 0.6,
                    child: Assets.icons.bubbles.popped.svg(
                      width: 22,
                      height: 22,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            if (today && member != null)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accentHighlight,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
