import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../widgets/points.dart';

/// Figma `v2-05 Зараховано`. The points are there at once: nobody has to
/// confirm them.
class ChoreDonePage extends StatelessWidget {
  const ChoreDonePage({super.key, required this.points, required this.onHome});

  final int points;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _RaysPainter(background: c.bgHighlight, ray: c.bgSurface),
        ),
        SetupScaffold(
          background: Colors.transparent,
          centered: true,
          actions: [
            AppButton(label: LocaleKeys.chores_toHome.tr(), onTap: onHome),
          ],
          children: [
            Center(
              child: SizedBox(
                width: 280,
                height: 270,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Assets.images.pigs.hero.svg(
                      width: 240,
                      excludeFromSemantics: true,
                    ),
                    for (final (x, y, angle, color) in [
                      (6.0, 40.0, -0.3, c.accentHighlight),
                      (146.0, -4.0, -1.1, c.accentOrange),
                      (262.0, 28.0, 0.6, c.statusOverdue),
                      (254.0, 232.0, -0.15, c.accentTertiary),
                      (22.0, 244.0, -0.8, c.accentSecondary),
                    ])
                      Positioned(
                        left: x,
                        top: y + 4,
                        child: Transform.rotate(
                          angle: angle,
                          child: Container(
                            width: 18,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s32),
            Text(
              LocaleKeys.chores_countedTitle.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.hero.copyWith(fontSize: 44),
            ),
            const SizedBox(height: AppSpacing.s16),
            Center(
              child: Semantics(
                label: LocaleKeys.chores_points.tr(args: ['$points']),
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: c.accentHighlight,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.outline, width: 2),
                  ),
                  child: PointsText(
                    '+$points',
                    style: AppTextStyles.bodyStrong,
                    coin: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter({required this.background, required this.ray});

  final Color background;
  final Color ray;

  static const _count = 16;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final center = Offset(size.width / 2, size.height * 0.36);
    final radius = size.longestSide * 1.2;
    const step = 2 * pi / _count;
    for (var i = 0; i < _count; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(
            center.dx + radius * cos(i * step),
            center.dy + radius * sin(i * step),
          )
          ..lineTo(
            center.dx + radius * cos((i + 0.5) * step),
            center.dy + radius * sin((i + 0.5) * step),
          )
          ..close(),
        Paint()..color = ray,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) =>
      old.background != background || old.ray != ray;
}
