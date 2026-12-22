import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/chore.dart';
import '../widgets/chore_icon_tile.dart';
import '../widgets/chore_text.dart';

/// The icon of the chore with a pencil: a tap opens the icons.
class ChoreIconButton extends StatelessWidget {
  const ChoreIconButton(this.icon, {super.key, required this.onTap});

  final ChoreIcon icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: true,
      label: LocaleKeys.choreForm_icon.tr(args: [ChoreText.icon(icon)]),
      child: Pressable(
        onTap: onTap,
        scale: 0.93,
        child: SizedBox.square(
          dimension: 52,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ChoreIconTile(
                icon,
                size: 48,
                color: c.accentSecondaryFaint,
                outlined: true,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.bgInverse,
                  ),
                  child: Icon(
                    Icons.edit_rounded,
                    size: 10,
                    color: c.textOnAccent,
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
