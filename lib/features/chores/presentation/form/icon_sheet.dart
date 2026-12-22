import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/app_sheet.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/chore.dart';
import '../widgets/chore_icon_tile.dart';
import '../widgets/chore_text.dart';

/// Figma `v2-45 Вибір іконки справи`. [guessed] when the app picked [icon]
/// by the title.
Future<ChoreIcon?> showIconSheet(
  BuildContext context, {
  required ChoreIcon icon,
  bool guessed = false,
}) => showAppSheet<ChoreIcon>(
  context,
  builder: (_) => _IconSheet(icon: icon, guessed: guessed),
);

class _IconSheet extends StatefulWidget {
  const _IconSheet({required this.icon, required this.guessed});

  final ChoreIcon icon;
  final bool guessed;

  @override
  State<_IconSheet> createState() => _IconSheetState();
}

class _IconSheetState extends State<_IconSheet> {
  late var _icon = widget.icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppSheet(
      children: [
        Text(
          LocaleKeys.choreForm_iconTitle.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.title,
        ),
        if (widget.guessed)
          Text(
            LocaleKeys.choreForm_iconDetails.tr(
              args: [ChoreText.icon(widget.icon)],
            ),
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              color: c.textSecondary,
            ),
          ),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Column(
            spacing: 14,
            children: [
              for (var i = 0; i < ChoreIcon.values.length; i += 4)
                Row(
                  children: [
                    for (final icon in ChoreIcon.values.skip(i).take(4))
                      Expanded(
                        child: _Cell(
                          icon,
                          selected: icon == _icon,
                          onTap: () => setState(() => _icon = icon),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppButton(
          label: LocaleKeys.common_done.tr(),
          onTap: () => Navigator.of(context).pop(_icon),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.icon, {required this.selected, required this.onTap});

  final ChoreIcon icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Pressable(
        onTap: onTap,
        scale: 0.93,
        child: Column(
          spacing: 6,
          children: [
            Container(
              width: 60,
              height: 60,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? c.accentOrange : c.bgBase,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? c.outline : c.borderDefault,
                  width: selected ? 2.5 : 2,
                ),
                boxShadow: [
                  if (selected)
                    BoxShadow(color: c.outline, offset: const Offset(0, 3)),
                ],
              ),
              child: ChoreIconImage(icon, size: 32),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                ChoreText.icon(icon),
                style: AppTextStyles.tab
                    .weight(selected ? FontWeight.w800 : FontWeight.w700)
                    .copyWith(
                      color: selected ? c.textPrimary : c.textSecondary,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
