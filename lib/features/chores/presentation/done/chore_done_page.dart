import 'dart:async';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/confetti.dart';
import '../../../../core/ui/widgets/rays.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../widgets/board_builder.dart';
import '../widgets/points.dart';
import '../widgets/waiting_card.dart';

/// Figma `v2-05 Зараховано`, and `v2-13` without the photo: with neighbours
/// the points come once nobody objects.
class ChoreDonePage extends StatefulWidget {
  const ChoreDonePage({
    super.key,
    required this.completion,
    required this.onHome,
  });

  final Completion completion;
  final VoidCallback onHome;

  @override
  State<ChoreDonePage> createState() => _ChoreDonePageState();
}

class _ChoreDonePageState extends State<ChoreDonePage>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final _pig = _part(0.18, 0.85, const ElasticOutCurve(0.65));
  late final _burst = _part(0.25, 0.7, Curves.easeOutCubic);
  late final _title = _part(0.3, 0.6, Curves.easeOutBack);
  late final _coins = _part(0.42, 0.72, Curves.easeOutBack);
  late final _button = _part(0.6, 1, Curves.easeOutCubic);

  Animation<double> _part(double begin, double end, Curve curve) =>
      _controller.drive(CurveTween(curve: Interval(begin, end, curve: curve)));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.value > 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (:points, :countsAt, :unpaid) = widget.completion;
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: RaysPainter(background: c.bgHighlight, ray: c.bgSurface),
        ),
        SetupScaffold(
          background: Colors.transparent,
          centered: true,
          actions: [
            FadeTransition(
              opacity: _button,
              child: SlideTransition(
                position: _button.drive(
                  Tween(begin: const Offset(0, 0.6), end: Offset.zero),
                ),
                child: AppButton(
                  label: LocaleKeys.chores_toHome.tr(),
                  onTap: widget.onHome,
                ),
              ),
            ),
          ],
          children: [
            Center(
              child: SizedBox(
                width: 280,
                height: 270,
                child: AnimatedBuilder(
                  animation: _burst,
                  // It jumps up from its feet.
                  child: ScaleTransition(
                    alignment: Alignment.bottomCenter,
                    scale: _pig,
                    child: Assets.images.pigs.hero.svg(
                      width: 240,
                      excludeFromSemantics: true,
                    ),
                  ),
                  builder: (context, pig) => Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      for (final (x, y, angle, color) in [
                        (6.0, 40.0, -0.3, c.accentHighlight),
                        (146.0, -4.0, -1.1, c.accentOrange),
                        (262.0, 28.0, 0.6, c.statusOverdue),
                        (254.0, 232.0, -0.15, c.accentTertiary),
                        (22.0, 244.0, -0.8, c.accentSecondary),
                      ])
                        // From behind the pig to its place.
                        Confetti(
                          left: lerpDouble(131, x, _burst.value)!,
                          top: lerpDouble(140, y + 4, _burst.value)!,
                          angle: angle + 4 * (1 - _burst.value),
                          color: color,
                        ),
                      pig!,
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s32),
            ScaleTransition(
              scale: _title,
              child: Text(
                LocaleKeys.chores_countedTitle.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.hero.copyWith(fontSize: 44),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            if (points == 0)
              FadeTransition(
                opacity: _button,
                child: Text(
                  (unpaid
                          ? LocaleKeys.fair_doneUnpaid
                          : LocaleKeys.fair_doneLimit)
                      .tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body,
                ),
              )
            else ...[
              Center(
                child: ScaleTransition(
                  scale: _coins,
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
              ),
              if (countsAt != null) ...[
                const SizedBox(height: AppSpacing.s16),
                FadeTransition(
                  opacity: _button,
                  child: WaitingCard(countsAt: countsAt),
                ),
              ],
            ],
          ],
        ),
      ],
    );
  }
}
