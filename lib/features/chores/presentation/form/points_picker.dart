import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/chore.dart';
import '../widgets/chore_text.dart';
import '../widgets/points.dart';

/// Easy, medium or hard: how many points a chore gives.
class PointsPicker extends StatelessWidget {
  const PointsPicker({
    super.key,
    required this.points,
    required this.onChanged,
  });

  final int points;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      spacing: 8,
      children: [
        for (final value in chorePoints)
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              selected: value == points,
              label:
                  '${ChoreText.difficulty(value)}, '
                  '${LocaleKeys.chores_points.tr(args: ['$value'])}',
              excludeSemantics: true,
              child: Pressable(
                onTap: () => onChanged(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  constraints: const BoxConstraints(minHeight: 76),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 10,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: value == points ? c.accentOrangeSoft : c.bgSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: value == points ? c.outline : c.borderDefault,
                      width: value == points ? 2.5 : 1.5,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PointsText(
                          '+$value',
                          style: AppTextStyles.title,
                          coin: 22,
                        ),
                        Text(
                          ChoreText.difficulty(value),
                          style: AppTextStyles.caption.weight(FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
