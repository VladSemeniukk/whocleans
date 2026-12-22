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
    this.failure,
    this.background,
    this.centered = false,
  });

  final List<Widget> children;
  final List<Widget> actions;
  final VoidCallback? onBack;

  /// Shown above [actions].
  final Failure? failure;
  final Color? background;

  /// Puts [children] in the middle of the free height.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final gap = bottomGap(context);
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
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
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RoundBackButton(onTap: onBack),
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
