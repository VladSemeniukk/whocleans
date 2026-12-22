import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import '../../domain/entities/chore.dart';

/// The icon of a chore on its square.
class ChoreIconTile extends StatelessWidget {
  const ChoreIconTile(
    this.icon, {
    super.key,
    this.size = 40,
    this.color,
    this.outlined = false,
  });

  final ChoreIcon icon;
  final double size;

  /// The screen background unless given.
  final Color? color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color ?? c.bgBase,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: outlined ? Border.all(color: c.outline, width: 2) : null,
      ),
      child: ChoreIconImage(icon, size: size * 0.6),
    );
  }
}

class ChoreIconImage extends StatelessWidget {
  const ChoreIconImage(this.icon, {super.key, required this.size});

  final ChoreIcon icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icons = Assets.icons.chores;
    return ThemedSvg(switch (icon) {
      ChoreIcon.trash => icons.trash,
      ChoreIcon.dishes => icons.dishes,
      ChoreIcon.floor => icons.floor,
      ChoreIcon.vacuum => icons.vacuum,
      ChoreIcon.windows => icons.windows,
      ChoreIcon.bathroom => icons.bathroom,
      ChoreIcon.stove => icons.stove,
      ChoreIcon.plants => icons.plants,
      ChoreIcon.laundry => icons.laundry,
      ChoreIcon.shopping => icons.shopping,
      ChoreIcon.pet => icons.pet,
      ChoreIcon.other => icons.other,
    }, size: size);
  }
}
