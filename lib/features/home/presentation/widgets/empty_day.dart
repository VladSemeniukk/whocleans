import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../chores/domain/chore_board.dart';

/// In place of the chores of today when there are none: the bucket sleeps, is
/// happy about what is done, or waits for the first chore.
class EmptyDay extends StatelessWidget {
  const EmptyDay(this.board, {super.key, required this.onAdd});

  final ChoreBoard board;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pictures = Assets.images.room;
    final done = board.doneToday.length;
    final (picture, color, title, text) = switch (board) {
      _ when done > 0 => (
        pictures.bucketHappy,
        c.accentHighlightSoft,
        LocaleKeys.emptyDay_done,
        LocaleKeys.emptyDay_doneText.plural(done),
      ),
      ChoreBoard(chores: []) => (
        pictures.bucketCurious,
        c.accentTertiaryFaint,
        LocaleKeys.emptyDay_none,
        LocaleKeys.emptyDay_noneText.tr(),
      ),
      _ => (
        pictures.bucketAsleep,
        c.accentSecondaryFaint,
        LocaleKeys.emptyDay_free,
        LocaleKeys.emptyDay_freeText.tr(),
      ),
    };
    return ComicCard(
      color: color,
      radius: 26,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          Row(
            spacing: AppSpacing.s12,
            children: [
              ThemedSvg(picture, size: 120, height: 99.2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s4,
                  children: [
                    Text(title.tr(), style: AppTextStyles.title),
                    Text(
                      text,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 14,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (board.chores.isEmpty)
            AppButton(label: LocaleKeys.chores_addFirst.tr(), onTap: onAdd),
        ],
      ),
    );
  }
}
