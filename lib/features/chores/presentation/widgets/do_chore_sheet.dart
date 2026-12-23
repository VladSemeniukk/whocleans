import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/app_sheet.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/chore_board.dart';
import 'chore_text.dart';

enum DoChoreAnswer { done, spin, swap, edit }

/// Figma `v2-56`, «Зробити замість нього», without the fines and the oinks.
/// A chore that waits for the wheel offers to spin it first.
Future<DoChoreAnswer?> showDoChoreSheet(
  BuildContext context, {
  required Turn turn,
  required bool mine,
  required DateTime now,
  bool canSwap = false,
}) {
  final late = turn.due.isBefore(now);
  return showAppSheet<DoChoreAnswer>(
    context,
    builder: (context) {
      final c = context.colors;
      final due = ChoreText.due(turn, now);
      final undecided = turn.member == null;
      final reward = turn.chore.rewardAt(now);
      return AppSheet(
        children: [
          Row(
            spacing: AppSpacing.s12,
            children: [
              (late ? Assets.images.pigs.surprised : Assets.images.pigs.hero)
                  .svg(width: 64, height: 64, excludeFromSemantics: true),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s4,
                  children: [
                    Text(turn.chore.title, style: AppTextStyles.title),
                    Text(
                      mine
                          ? due
                          : '${turn.member?.name ?? LocaleKeys.wheel_decides.tr()} · $due',
                      style: AppTextStyles.caption
                          .weight(FontWeight.w700)
                          .copyWith(
                            color: late ? c.statusDanger : c.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (undecided)
            AppButton(
              label: LocaleKeys.wheel_open.tr(),
              kind: AppButtonKind.accent,
              onTap: () => Navigator.of(context).pop(DoChoreAnswer.spin),
            ),
          AppButton(
            label: reward == 0
                ? LocaleKeys.chores_complete.tr()
                : (mine || undecided
                          ? LocaleKeys.chores_doMine
                          : LocaleKeys.chores_doInstead)
                      .tr(args: ['$reward']),
            kind: undecided ? AppButtonKind.dark : AppButtonKind.accent,
            onTap: () => Navigator.of(context).pop(DoChoreAnswer.done),
          ),
          if (canSwap)
            AppButton(
              label: LocaleKeys.swap_open.tr(),
              kind: AppButtonKind.outlined,
              onTap: () => Navigator.of(context).pop(DoChoreAnswer.swap),
            ),
          AppButton(
            label: LocaleKeys.chores_notYet.tr(),
            kind: AppButtonKind.outlined,
            onTap: () => Navigator.of(context).pop(),
          ),
          if (ChoreText.unpaid(turn.chore, now) ??
                  (mine || undecided
                      ? null
                      : LocaleKeys.chores_insteadDetails.tr())
              case final note?)
            Text(
              note,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(color: c.textSecondary),
            ),
          AppButton(
            label: LocaleKeys.choreEdit_open.tr(),
            kind: AppButtonKind.text,
            onTap: () => Navigator.of(context).pop(DoChoreAnswer.edit),
          ),
        ],
      );
    },
  );
}
