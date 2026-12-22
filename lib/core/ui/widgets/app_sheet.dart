import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// Opens an [AppSheet] over the screen.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  // Over the tab bar too.
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  barrierColor: context.colors.bgInverse.withValues(alpha: 0.55),
  builder: builder,
);

/// The bottom sheet from Figma (`Sheet`): an outline on the top edge, a
/// grabber, and content that scrolls when it is too tall.
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.children,
    this.spacing = AppSpacing.s12,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const corners = BorderRadius.vertical(top: Radius.circular(32));
    return Padding(
      // Above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        // The outline shows on the top edge and the corners only.
        decoration: BoxDecoration(color: c.outline, borderRadius: corners),
        child: Container(
          margin: const EdgeInsets.only(top: 2.5),
          decoration: BoxDecoration(color: c.bgSurface, borderRadius: corners),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: AppSpacing.s24),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.s12,
                AppSpacing.screen,
                0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: spacing,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: c.borderDefault,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                  ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
