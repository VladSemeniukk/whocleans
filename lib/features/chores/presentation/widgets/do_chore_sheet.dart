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

/// Figma `v2-56`, «Зробити замість нього», without the fines and the oinks.
/// `true` when the chore is done.
Future<bool> showDoChoreSheet(
  BuildContext context, {
  required Turn turn,
  required bool mine,
  required DateTime now,
}) async {
  final late = turn.due.isBefore(now);
  final done = await showAppSheet<bool>(
    context,
    builder: (context) {
      final c = context.colors;
      final due = ChoreText.due(turn, now);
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
                      mine ? due : '${turn.member.name} · $due',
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
          AppButton(
            label:
                (mine ? LocaleKeys.chores_doMine : LocaleKeys.chores_doInstead)
                    .tr(args: ['${turn.chore.points}']),
            kind: AppButtonKind.accent,
            onTap: () => Navigator.of(context).pop(true),
          ),
          AppButton(
            label: LocaleKeys.chores_notYet.tr(),
            kind: AppButtonKind.outlined,
            onTap: () => Navigator.of(context).pop(false),
          ),
          if (!mine)
            Text(
              LocaleKeys.chores_insteadDetails.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(color: c.textSecondary),
            ),
        ],
      );
    },
  );
  return done ?? false;
}
