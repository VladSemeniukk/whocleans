import 'package:material_ui/material_ui.dart';

import '../../../gen/assets.gen.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'comic_card.dart';

/// Hriazniulka and what she says, side by side.
class TalkingPig extends StatelessWidget {
  const TalkingPig(this.text, {super.key, this.details});

  final String text;
  final String? details;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s12,
      children: [
        Assets.images.pigs.hero.svg(
          width: 96,
          height: 96,
          excludeFromSemantics: true,
        ),
        Expanded(
          child: ComicCard(
            radius: 18,
            raised: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Text(text, style: AppTextStyles.title),
                if (details case final details?)
                  Text(details, style: AppTextStyles.body),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
