import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/setup_scaffold.dart';
import '../../../core/ui/widgets/speech_bubble.dart';
import '../../../gen/assets.gen.dart';
import '../../../gen/locale_keys.gen.dart';

/// Figma `v2-02 Знайомство`: washed, it jumps out and says who it is.
class MeetPage extends StatefulWidget {
  const MeetPage({super.key, required this.onNext, required this.onBack});

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  State<MeetPage> createState() => _MeetPageState();
}

class _MeetPageState extends State<MeetPage>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  late final _pig = _controller.drive(
    CurveTween(curve: const Interval(0.15, 0.8, curve: ElasticOutCurve(0.65))),
  );
  late final _bubble = _controller.drive(
    CurveTween(curve: const Interval(0.6, 0.9, curve: Curves.easeOutBack)),
  );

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
  Widget build(BuildContext context) => SetupScaffold(
    onBack: widget.onBack,
    step: 2 / 3,
    centered: true,
    actions: [
      AppButton(label: LocaleKeys.onboarding_hello.tr(), onTap: widget.onNext),
    ],
    children: [
      ScaleTransition(
        alignment: Alignment.bottomCenter,
        scale: _bubble,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 312),
            // A larger text would break the words.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.5,
              child: SpeechBubble(
                LocaleKeys.onboarding_meetBubble.tr(),
                fontSize: 22,
                tail: BubbleTail.center,
              ),
            ),
          ),
        ),
      ),
      ScaleTransition(
        alignment: Alignment.bottomCenter,
        scale: _pig,
        child: Assets.images.pigs.hero.svg(
          height: 273,
          excludeFromSemantics: true,
        ),
      ),
      const SizedBox(height: AppSpacing.s32),
      Text(
        LocaleKeys.onboarding_meetDetails.tr(),
        textAlign: TextAlign.center,
        style: AppTextStyles.body.copyWith(
          fontSize: 15,
          color: context.colors.textSecondary,
        ),
      ),
    ],
  );
}
