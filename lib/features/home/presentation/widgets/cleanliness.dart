import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';

/// Figma `Чистота`: a bubble for each chore of today, whole once it is done.
class Cleanliness extends StatelessWidget {
  const Cleanliness({super.key, required this.done, required this.total});

  final int done;
  final int total;

  static const _maxBubbles = 5;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final icons = Assets.icons.bubbles;
    return Semantics(
      label: LocaleKeys.home_cleanliness.tr(args: ['$done', '$total']),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: c.bgSurface.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: c.outline, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            // Too many to draw: one stands for all.
            if (total > _maxBubbles)
              icons.full.svg(width: 22, height: 22)
            else
              for (var i = 0; i < total; i++)
                (i < done ? icons.full : icons.popped).svg(
                  width: 22,
                  height: 22,
                ),
            Text('$done/$total', style: AppTextStyles.label),
          ],
        ),
      ),
    );
  }
}
