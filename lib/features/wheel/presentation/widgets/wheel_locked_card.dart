import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../gen/locale_keys.gen.dart';

/// Figma `Wheel locked`: alone there is nobody to spin it for.
class WheelLockedCard extends StatelessWidget {
  const WheelLockedCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      foregroundPainter: _DashedBorder(c.borderDefault),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: c.bgSurface,
          borderRadius: BorderRadius.circular(_DashedBorder.radius),
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.accentHighlight,
              ),
              child: ExcludeSemantics(
                child: Text(
                  '2+',
                  textScaler: TextScaler.noScaling,
                  style: AppTextStyles.title.copyWith(fontSize: 18),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    LocaleKeys.wheel_locked.tr(),
                    style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
                  ),
                  Text(
                    LocaleKeys.wheel_lockedDetails.tr(),
                    style: AppTextStyles.caption.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  static const radius = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(radius - 1),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final line in path.computeMetrics()) {
      for (var at = 0.0; at < line.length; at += 10) {
        canvas.drawPath(line.extractPath(at, at + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
