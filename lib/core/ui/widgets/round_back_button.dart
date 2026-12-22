import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'pressable.dart';

class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: Pressable(
        onTap: onTap,
        scale: 0.9,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, color: c.bgMuted),
          child: Icon(Icons.chevron_left_rounded, color: c.textPrimary),
        ),
      ),
    );
  }
}
