import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/theme/bottom_gap.dart';
import '../../../../core/ui/widgets/rays.dart';
import '../../../../core/ui/widgets/speech_bubble.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';

/// Figma `v2-34 Intro`. It starts as the splash screen of the phone: the pig
/// in the middle and nothing else. Usually the app is ready before it moves.
class Intro extends StatefulWidget {
  const Intro({super.key});

  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> with TickerProviderStateMixin {
  static const _splashPig = 128.0;
  static const _pigSize = 220.0;

  /// The first [_wait] nothing moves.
  static const _wait = 0.35;
  late final _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  );
  late final _pig = _part(_wait, 0.6, Curves.easeOutBack);
  late final _rays = _part(_wait, 0.6, Curves.easeOut);
  late final _name = _part(0.42, 0.72, Curves.easeOutCubic);
  late final _rest = _part(0.68, 0.85, Curves.easeOut);

  Animation<double> _part(double begin, double end, Curve curve) =>
      _enter.drive(CurveTween(curve: Interval(begin, end, curve: curve)));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_enter.value > 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
      return;
    }
    unawaited(_enter.forward());
    unawaited(_turn.repeat());
  }

  @override
  void dispose() {
    _enter.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: _rays,
            child: CustomPaint(
              painter: RaysPainter(
                background: c.bgBase,
                ray: c.accentPrimary.withValues(alpha: 0.12),
                center: 0.5,
                count: 8,
                turn: _turn,
              ),
            ),
          ),
          // The same place as on the splash screen, whatever the insets.
          Center(
            child: AnimatedBuilder(
              animation: _pig,
              child: Assets.images.pigs.hero.svg(
                width: _pigSize,
                height: _pigSize,
                excludeFromSemantics: true,
              ),
              builder: (_, pig) => Transform.scale(
                scale:
                    (_splashPig + (_pigSize - _splashPig) * _pig.value) /
                    _pigSize,
                child: pig,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, box) => Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.screen,
                right: AppSpacing.screen,
                top: box.maxHeight / 2 + _pigSize / 2 + AppSpacing.s16,
                bottom: bottomGap(context),
              ),
              // It is on screen for seconds and has no place to scroll.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Column(
                  children: [
                    _enterWith(
                      _name,
                      FittedBox(fit: BoxFit.scaleDown, child: _wordmark(c)),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    _enterWith(
                      _rest,
                      Text(
                        LocaleKeys.intro_tagline.tr(),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: _enterWith(
                          _rest,
                          FittedBox(fit: BoxFit.scaleDown, child: _loading(c)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _enterWith(Animation<double> part, Widget child) => FadeTransition(
    opacity: part,
    child: AnimatedBuilder(
      animation: part,
      child: child,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, 8 * (1 - part.value)),
        child: child,
      ),
    ),
  );

  /// The question mark is the logo.
  Widget _wordmark(AppColors c) {
    final name = LocaleKeys.appTitle.tr();
    final word = name.endsWith('?') ? name.substring(0, name.length - 1) : name;
    return Text.rich(
      TextSpan(
        text: word,
        children: [
          if (word != name)
            TextSpan(
              text: '?',
              style: TextStyle(color: c.accentPrimary),
            ),
        ],
      ),
      style: AppTextStyles.hero.copyWith(fontSize: 60, height: 1.1),
    );
  }

  Widget _loading(AppColors c) => Column(
    children: [
      Semantics(
        liveRegion: true,
        child: SpeechBubble(
          LocaleKeys.intro_loading.tr(),
          tail: BubbleTail.none,
        ),
      ),
      AnimatedBuilder(
        animation: _turn,
        builder: (_, _) => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s8,
          children: [
            for (final (i, color) in [
              c.accentPrimary,
              c.accentHighlight,
              c.accentTertiary,
            ].indexed)
              Opacity(
                // One after another, half a second each.
                opacity: (_turn.value * 40).floor() % 3 == i ? 1 : 0.4,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
