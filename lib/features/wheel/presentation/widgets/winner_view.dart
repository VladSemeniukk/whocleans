import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/theme/bottom_gap.dart';
import '../../../../core/ui/widgets/confetti.dart';
import '../../../../core/ui/widgets/pig_scene.dart';
import '../../../../core/ui/widgets/rays.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../chores/presentation/widgets/points.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../../room/domain/entities/room.dart';

/// Figma `v2-04 Переможець`, without the swap, and `v2-66 Онбординг ·
/// демо-переможець`.
class WinnerView extends StatelessWidget {
  const WinnerView({
    super.key,
    required this.winner,
    required this.details,
    required this.points,
    required this.due,
    required this.color,
    required this.appear,
    required this.bubble,
    required this.actions,
    this.note,
  });

  final Member winner;

  /// What they do now.
  final String details;
  final int points;

  /// By when, after the points.
  final String due;

  /// Of the winner's sector on the wheel.
  final Color color;

  /// Brings in the winner first, then what is below.
  final Animation<double> appear;

  /// What the pig says.
  final String bubble;
  final List<Widget> actions;

  /// Below the points: who was not in the game.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      painter: RaysPainter(
        background: color,
        ray: c.bgSurface.withValues(alpha: 0.18),
        center: 0.39,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s20,
            AppSpacing.screen,
            bottomGap(context),
          ),
          // One screen that does not scroll.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _grow(
                    // A long name of the chore makes all of it a little smaller:
                    // it must not go under the bubble.
                    LayoutBuilder(
                      builder: (context, box) => FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: box.maxWidth,
                          child: Column(
                            children: [
                              _chip(context),
                              const SizedBox(height: AppSpacing.s20),
                              _portrait(c),
                              const SizedBox(height: AppSpacing.s16),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  winner.name.toUpperCase(),
                                  style: AppTextStyles.hero.copyWith(
                                    fontSize: 72,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                              Text(
                                details,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.heading.copyWith(
                                  fontSize: 28,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.s16),
                              _points(c),
                              if (note case final note?) ...[
                                const SizedBox(height: AppSpacing.s12),
                                Text(
                                  note,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyStrong,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                _rise(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PigScene(
                        pig: Assets.images.pigs.hero,
                        text: bubble,
                        size: 120,
                      ),
                      for (final (i, action) in actions.indexed)
                        Padding(
                          padding: EdgeInsets.only(
                            top: i == 0 ? 0 : AppSpacing.s8,
                          ),
                          child: action,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Out of the middle of the wheel, which is a little below.
  Widget _grow(Widget child) => ScaleTransition(
    alignment: const Alignment(0, 0.45),
    scale: appear.drive(
      Tween(begin: 0.3, end: 1.0).chain(
        CurveTween(curve: const Interval(0.1, 0.8, curve: Curves.easeOutCubic)),
      ),
    ),
    child: FadeTransition(
      opacity: appear.drive(CurveTween(curve: const Interval(0.1, 0.4))),
      child: child,
    ),
  );

  Widget _rise(Widget child) {
    final late = appear.drive(
      CurveTween(curve: const Interval(0.55, 1, curve: Curves.easeOutCubic)),
    );
    return FadeTransition(
      opacity: late,
      child: SlideTransition(
        position: late.drive(
          Tween(begin: const Offset(0, 0.35), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }

  Widget _chip(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: context.colors.bgInverse,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        LocaleKeys.wheel_result.tr(),
        style: AppTextStyles.bodyStrong.copyWith(
          fontSize: 14,
          letterSpacing: 1.4,
          color: context.colors.textOnAccent,
        ),
      ),
    ),
  );

  Widget _portrait(AppColors c) => SizedBox(
    width: 320,
    height: 260,
    child: FittedBox(
      child: SizedBox(
        width: 320,
        height: 260,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: 196,
              height: 196,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.outline,
              ),
              child: PigAvatar(winner.pig, size: 184),
            ),
            Positioned(
              top: 30,
              child: Transform.rotate(
                angle: 8 * pi / 180,
                child: ThemedSvg(
                  Assets.icons.wheel.crown,
                  size: 85,
                  height: 45,
                ),
              ),
            ),
            for (final (x, y, angle, paper) in [
              (6.0, 34.0, -0.35, c.accentHighlight),
              (284.0, 14.0, 0.52, c.statusOverdue),
              (26.0, 240.0, -0.79, c.bgSurface),
              (296.0, 220.0, -0.17, c.accentTertiary),
              (186.0, 8.0, -1.05, c.accentOrange),
            ])
              Confetti(
                left: x,
                top: y,
                angle: angle,
                // Not lost on the background.
                color: paper == color ? c.accentSecondary : paper,
              ),
          ],
        ),
      ),
    ),
  );

  Widget _points(AppColors c) {
    final style = AppTextStyles.bodyStrong.copyWith(fontSize: 15);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color == c.accentHighlight ? c.bgSurface : c.accentHighlight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.outline, width: 2),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          PointsText('+$points', style: style, coin: 17),
          Text(' · $due', style: style),
        ],
      ),
    );
  }
}
