import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'pressable.dart';

/// Two or three views to switch between. [strong] is the outlined one at the
/// top of a tab (Figma `Filter`), the other sits inside a form (`Режим`).
class Segments<T> extends StatelessWidget {
  const Segments({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.strong = false,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelect;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.all(strong ? 4 : 3),
      decoration: BoxDecoration(
        color: strong ? c.bgSurface : c.bgMuted,
        borderRadius: BorderRadius.circular(strong ? 18 : 14),
        border: strong
            ? Border.all(
                color: c.outline,
                width: 2,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
      ),
      child: Row(
        children: [
          for (final MapEntry(key: value, value: label) in options.entries)
            Expanded(child: _segment(c, value, label)),
        ],
      ),
    );
  }

  Widget _segment(AppColors c, T value, String label) {
    final open = value == selected;
    final (background, foreground) = switch ((open, strong)) {
      (true, true) => (c.bgInverse, c.textOnAccent),
      (true, false) => (c.bgSurface, c.textPrimary),
      _ => (null, c.textSecondary),
    };
    return Semantics(
      container: true,
      button: true,
      selected: open,
      child: Pressable(
        onTap: () => onSelect(value),
        child: Container(
          constraints: BoxConstraints(minHeight: strong ? 34 : 31),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(strong ? 14 : 11),
            border: open && !strong
                ? Border.all(color: c.outline, width: 1.5)
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.label.copyWith(
                fontSize: strong ? 13 : 12,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
