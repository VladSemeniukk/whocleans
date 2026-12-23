import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../gen/locale_keys.gen.dart';
import 'chore_text.dart';

/// Figma `v2-13`, «Чекаємо на сусідів»: until when they can object.
class WaitingCard extends StatelessWidget {
  const WaitingCard({super.key, required this.countsAt});

  final DateTime countsAt;

  @override
  Widget build(BuildContext context) => ComicCard(
    radius: 20,
    child: Row(
      spacing: AppSpacing.s12,
      children: [
        Icon(
          Icons.schedule_rounded,
          size: 32,
          color: context.colors.accentSecondary,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                LocaleKeys.fair_waitTitle.tr(),
                style: AppTextStyles.bodyStrong,
              ),
              Text(
                LocaleKeys.fair_waitDetails.tr(
                  args: [ChoreText.clock(countsAt)],
                ),
                style: AppTextStyles.caption.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
