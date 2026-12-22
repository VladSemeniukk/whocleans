import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ui/theme/app_colors.dart';
import '../../core/ui/theme/app_dimens.dart';
import '../../core/ui/theme/app_text_styles.dart';
import '../../core/ui/widgets/pressable.dart';
import '../../core/ui/widgets/themed_svg.dart';
import '../../gen/assets.gen.dart';
import '../../gen/locale_keys.gen.dart';

/// The main screens, each a tab with its own stack, in the order of the bar.
enum MainTab { home, rating, chores }

/// The bar from Figma (`Nav pill` and `Wheel FAB`): a white pill with the
/// tabs and the round wheel button beside it, both floating over the screen.
class MainTabBar extends StatelessWidget {
  const MainTabBar({
    super.key,
    required this.current,
    required this.onTab,
    required this.onWheel,
  });

  final MainTab current;
  final ValueChanged<MainTab> onTab;
  final VoidCallback onWheel;

  static const _pillHeight = 62.0;

  /// Every tap answers with a light tap of vibration.
  static void _felt(VoidCallback action) {
    unawaited(HapticFeedback.lightImpact());
    action();
  }

  /// Figma leaves 16 under the bar on an iPhone, whose home indicator area
  /// is 34. A gesture line is thin, so the bar may sit partly in its area;
  /// the Android buttons are 48 high and must stay clear.
  static double _gapBelow(double inset) =>
      inset > 40 ? inset + AppSpacing.s8 : math.max(AppSpacing.s16, inset - 18);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget tab(MainTab tab, SvgGenImage icon, SvgGenImage open, String label) =>
        Expanded(
          child: _Tab(
            icon: tab == current ? open : icon,
            label: label,
            selected: tab == current,
            onTap: () => _felt(() => onTab(tab)),
          ),
        );
    final icons = Assets.icons.tabs;

    // The labels grow a little with the text size, like the system tab bars,
    // and shrink to fit after that.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          _gapBelow(MediaQuery.paddingOf(context).bottom),
        ),
        child: Row(
          spacing: AppSpacing.s16,
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: _pillHeight),
                decoration: BoxDecoration(
                  color: c.bgSurface,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: c.outline.withValues(alpha: 0.08),
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      offset: Offset(0, 6),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    tab(
                      MainTab.home,
                      icons.home,
                      icons.homeActive,
                      LocaleKeys.tabs_home.tr(),
                    ),
                    tab(
                      MainTab.rating,
                      icons.rating,
                      icons.ratingActive,
                      LocaleKeys.tabs_rating.tr(),
                    ),
                    tab(
                      MainTab.chores,
                      icons.chores,
                      icons.choresActive,
                      LocaleKeys.tabs_chores.tr(),
                    ),
                  ],
                ),
              ),
            ),
            _WheelButton(onTap: () => _felt(onWheel)),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final SvgGenImage icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const _pop = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Pressable(
        onTap: onTap,
        scale: 0.9,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              AnimatedSwitcher(
                duration: still ? Duration.zero : _pop,
                // A fade in, and a scale that goes a little past 1 and back.
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: animation.drive(
                      Tween(
                        begin: 0.8,
                        end: 1.0,
                      ).chain(CurveTween(curve: Curves.easeOutBack)),
                    ),
                    child: child,
                  ),
                ),
                child: ThemedSvg(icon, key: ValueKey(icon.path), size: 26),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppTextStyles.tab
                      .weight(selected ? FontWeight.w800 : FontWeight.w700)
                      .copyWith(
                        color: selected ? c.textPrimary : c.textSecondary,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma `Wheel FAB`: opens the wheel over the tabs.
class _WheelButton extends StatelessWidget {
  const _WheelButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: true,
      label: LocaleKeys.tabs_wheel.tr(),
      child: Pressable(
        onTap: onTap,
        scale: 0.9,
        child: Container(
          width: 66,
          height: 66,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.bgInverse,
            boxShadow: [
              BoxShadow(
                color: c.accentOrange.withValues(alpha: 0.45),
                offset: const Offset(0, 6),
                blurRadius: 18,
              ),
            ],
          ),
          child: CustomPaint(
            painter: _WheelPainter(
              // Clockwise from the right, as in Figma.
              segments: [
                c.accentSecondary,
                c.accentOrange,
                c.accentTertiary,
                c.accentHighlight,
              ],
              hub: c.bgSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter({required this.segments, required this.hub});

  final List<Color> segments;
  final Color hub;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final sweep = 2 * math.pi / segments.length;
    for (final (i, color) in segments.indexed) {
      canvas.drawArc(rect, i * sweep, sweep, true, Paint()..color = color);
    }
    canvas.drawCircle(rect.center, 5, Paint()..color = hub);
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.hub != hub || !listEquals(old.segments, segments);
}
