import 'package:material_ui/material_ui.dart';

import '../../result/failure.dart';
import '../failure_text.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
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
  });

  final List<Widget> children;
  final List<Widget> actions;
  final VoidCallback? onBack;

  /// The place on the way to the room, from 1 to [steps]. Next to the back
  /// button.
  final int? step;

  /// The profile, the kind of home, its chores, the invitation.
  static const steps = 4;

  /// Shown above [actions].
  final Failure? failure;
  final Color? background;

  /// Puts [children] in the middle of the free height.
  final bool centered;

  /// Under the last button. The home indicator area of an iPhone (34) is
  /// gap enough; an Android gesture line or the buttons need 16 above them.
  static double bottomGap(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    return ios && inset > AppSpacing.s16 ? inset : inset + AppSpacing.s16;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        minimum: EdgeInsets.only(bottom: bottomGap(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onBack case final onBack?)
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
                    RoundBackButton(onTap: onBack),
                    if (step case final step?)
                      Expanded(
                        child: Row(
                          spacing: 6,
                          children: [
                            for (var i = 1; i <= steps; i++)
                              Expanded(
                                child: Container(
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: i <= step
                                        ? c.accentSecondary
                                        : c.bgMuted,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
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
                    child: Column(
                      mainAxisAlignment: centered
                          ? MainAxisAlignment.center
                          : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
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
