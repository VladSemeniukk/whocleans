import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';

/// «+3» and the coin, in the color of the text around.
class PointsText extends StatelessWidget {
  const PointsText(
    this.text, {
    super.key,
    this.style = AppTextStyles.label,
    this.coin = 16,
  });

  final String text;
  final TextStyle style;
  final double coin;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      Flexible(child: Text(text, style: style)),
      ThemedSvg(Assets.icons.coin, size: coin),
    ],
  );
}

/// The yellow label with the points of a chore; turquoise once it is done,
/// grey while they do not count.
class PointsBadge extends StatelessWidget {
  const PointsBadge(
    this.points, {
    super.key,
    this.done = false,
    this.pending = false,
  });

  final int points;
  final bool done;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: LocaleKeys.chores_points.tr(args: ['$points']),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: pending
              ? c.bgMuted
              : done
              ? c.accentSecondarySoft
              : c.accentHighlight,
          borderRadius: BorderRadius.circular(11),
        ),
        child: PointsText(
          '+$points',
          style: AppTextStyles.label.copyWith(
            fontSize: 12,
            color: c.textPrimary,
          ),
          coin: 14,
        ),
      ),
    );
  }
}
