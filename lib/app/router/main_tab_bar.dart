import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ui/theme/app_colors.dart';
import '../../core/ui/theme/app_dimens.dart';
import '../../core/ui/theme/app_text_styles.dart';
import '../../core/ui/widgets/pressable.dart';
import '../../core/ui/widgets/themed_svg.dart';
import '../../core/ui/widgets/wheel_icon.dart';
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
    required this.wheelWaits,
    required this.onTab,
    required this.onWheel,
  });

  final MainTab current;

  /// A chore of today waits until somebody spins the wheel.
  final bool wheelWaits;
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
            _WheelButton(waits: wheelWaits, onTap: () => _felt(onWheel)),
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

/// Figma `Wheel FAB`: opens the wheel over the tabs. While a chore waits for
/// the wheel, it glows, and every few seconds it spins and flashes.
class _WheelButton extends StatefulWidget {
  const _WheelButton({required this.waits, required this.onTap});

  final bool waits;
  final VoidCallback onTap;

  @override
  State<_WheelButton> createState() => _WheelButtonState();
}

class _WheelButtonState extends State<_WheelButton>
    with SingleTickerProviderStateMixin {
  static const _rest = Duration(seconds: 5);

  late final _spin =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1700),
      )..addStatusListener((status) {
        if (status.isCompleted) _timer = Timer(_rest, _call);
      });
  // Full of speed at once, then slower and slower, like the big one.
  late final _turns = _spin.drive(
    Tween(begin: 0.0, end: 3.0).chain(CurveTween(curve: Curves.easeOutCubic)),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.waits) _soon();
  }

  @override
  void didUpdateWidget(_WheelButton old) {
    super.didUpdateWidget(old);
    if (widget.waits == old.waits) return;
    _timer?.cancel();
    // One that spins now comes to its end.
    if (widget.waits && !_spin.isAnimating) _soon();
  }

  /// Not together with the opening of the screen.
  void _soon() => _timer = Timer(const Duration(milliseconds: 600), _call);

  void _call() {
    if (!mounted || !widget.waits) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    unawaited(_spin.forward(from: 0));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: true,
      label: LocaleKeys.tabs_wheel.tr(),
      value: widget.waits ? LocaleKeys.tabs_wheelWaits.tr() : null,
      child: Pressable(
        onTap: widget.onTap,
        scale: 0.9,
        child: AnimatedBuilder(
          animation: _spin,
          child: RotationTransition(
            turns: _turns,
            child: const WheelIcon(size: 66),
          ),
          builder: (context, wheel) {
            // Up and down again within a spin.
            final flash = math.sin(_spin.value * math.pi);
            return AnimatedContainer(
              duration: _spin.isAnimating
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: c.accentOrange.withValues(alpha: 0.45),
                    offset: const Offset(0, 6),
                    blurRadius: 18,
                  ),
                  if (widget.waits)
                    BoxShadow(
                      color: c.accentHighlight.withValues(
                        alpha: 0.7 + 0.3 * flash,
                      ),
                      blurRadius: 12 + 14 * flash,
                      spreadRadius: 3 + 5 * flash,
                    ),
                ],
              ),
              child: wheel,
            );
          },
        ),
      ),
    );
  }
}
