import 'package:material_ui/material_ui.dart';

import '../../result/failure.dart';
import '../failure_text.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../theme/bottom_gap.dart';
import 'round_back_button.dart';

/// A screen before the room: what it is about, and the buttons at the
/// bottom. The content scrolls when the keyboard or a large text leaves too
/// little room.
class SetupScaffold extends StatelessWidget {
  const SetupScaffold({
    super.key,
    required this.children,
    this.actions = const [],
    this.onBack,
    this.step,
    this.failure,
    this.background,
    this.centered = false,
    this.stretched = false,
  });

  final List<Widget> children;
  final List<Widget> actions;
  final VoidCallback? onBack;

  /// The place on the way to the room, up to [steps]. Next to the back
  /// button. The onboarding is a part of the first step.
  final double? step;

  /// The profile, the kind of home, its chores, the invitation.
  static const steps = 4;

  /// Shown above [actions].
  final Failure? failure;
  final Color? background;

  /// Puts [children] in the middle of the free height.
  final bool centered;

  /// One of [children] is [Expanded] and takes the free height.
  final bool stretched;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final gap = bottomGap(context);
    final content = Column(
      mainAxisAlignment: centered
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onBack != null || step != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s8,
                  AppSpacing.screen,
                  0,
                ),
                child: Row(
                  spacing: AppSpacing.s16,
                  children: [
                    if (onBack case final onBack?)
                      RoundBackButton(onTap: onBack)
                    else
                      const SizedBox.square(dimension: 44),
                    if (step case final step?)
                      Expanded(
                        child: Row(
                          spacing: 6,
                          children: [
                            for (var i = 1; i <= steps; i++)
                              Expanded(
                                child: _Progress((step - i + 1).clamp(0, 1)),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                    vertical: AppSpacing.s16,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: box.maxHeight > AppSpacing.s32
                          ? box.maxHeight - AppSpacing.s32
                          : 0,
                    ),
                    child: stretched
                        ? IntrinsicHeight(child: content)
                        : content,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screen,
                0,
                AppSpacing.screen,
                gap,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s12,
                children: [
                  if (failure case final failure?)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        failure.text,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.label.copyWith(
                          color: c.statusDanger,
                        ),
                      ),
                    ),
                  ...actions,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.value);

  final double value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(4);
    return Container(
      height: 8,
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(color: c.bgMuted, borderRadius: radius),
      child: FractionallySizedBox(
        widthFactor: value,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.accentSecondary,
            borderRadius: radius,
          ),
          child: const SizedBox(height: 8),
        ),
      ),
    );
  }
}
