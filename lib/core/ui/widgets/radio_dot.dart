import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The circle of an option that is one of several. Decorative: the option
/// says that it is selected.
class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? c.accentOrange : null,
        border: Border.all(
          color: selected ? c.outline : c.borderDefault,
          width: 2,
        ),
      ),
    );
  }
}
