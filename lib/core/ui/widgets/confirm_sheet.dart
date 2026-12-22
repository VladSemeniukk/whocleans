import 'package:material_ui/material_ui.dart';

import '../../../gen/assets.gen.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'app_button.dart';
import 'app_sheet.dart';

/// Asks before an action that is hard to undo. `false` when the sheet is
/// closed in any other way than by [confirm].
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required List<String> consequences,
  required String confirm,
  required String cancel,
}) async {
  final confirmed = await showAppSheet<bool>(
    context,
    builder: (_) => ConfirmSheet(
      title: title,
      consequences: consequences,
      confirm: confirm,
      cancel: cancel,
    ),
  );
  return confirmed ?? false;
}

/// Figma `v2-44 Вийти з кімнати · підтвердження`.
class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({
    super.key,
    required this.title,
    required this.consequences,
    required this.confirm,
    required this.cancel,
  });

  final String title;

  /// What happens after [confirm], one line each.
  final List<String> consequences;
  final String confirm;
  final String cancel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppSheet(
      children: [
        Assets.images.pigs.surprised.svg(
          height: 110,
          excludeFromSemantics: true,
        ),
        Text(title, textAlign: TextAlign.center, style: AppTextStyles.title),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: AppSpacing.s12,
          ),
          decoration: BoxDecoration(
            color: c.statusDangerSoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            spacing: AppSpacing.s8,
            children: [for (final text in consequences) _Consequence(text)],
          ),
        ),
        AppButton(
          label: confirm,
          kind: AppButtonKind.danger,
          onTap: () => Navigator.of(context).pop(true),
        ),
        AppButton(
          label: cancel,
          kind: AppButtonKind.outlined,
          onTap: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

class _Consequence extends StatelessWidget {
  const _Consequence(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s8,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.colors.statusDanger,
          ),
        ),
        Expanded(
          child: Text(text, style: AppTextStyles.label.weight(FontWeight.w700)),
        ),
      ],
    );
  }
}
