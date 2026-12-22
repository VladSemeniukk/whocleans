import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// A card with the thick comic outline, and with its hard shadow if
/// [raised].
class ComicCard extends StatelessWidget {
  const ComicCard({
    super.key,
    required this.child,
    this.color,
    this.radius = AppRadius.lg,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.raised = false,
  });

  final Widget child;

  /// White unless given.
  final Color? color;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.bgSurface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: c.outline,
          width: 2,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        boxShadow: [
          if (raised)
            BoxShadow(
              color: c.outline,
              offset: const Offset(0, 3),
              spreadRadius: 2,
            ),
        ],
      ),
      child: child,
    );
  }
}
