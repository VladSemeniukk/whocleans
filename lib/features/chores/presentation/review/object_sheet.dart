import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/app_sheet.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/done_chore.dart';

/// Asks what is wrong with a chore that is marked as done. An empty text is
/// fine; `null` when the sheet is closed.
Future<String?> showObjectSheet(BuildContext context) =>
    showAppSheet<String>(context, builder: (_) => const _ObjectSheet());

class _ObjectSheet extends StatefulWidget {
  const _ObjectSheet();

  @override
  State<_ObjectSheet> createState() => _ObjectSheetState();
}

class _ObjectSheetState extends State<_ObjectSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppSheet(
      children: [
        Text(LocaleKeys.fair_objectTitle.tr(), style: AppTextStyles.title),
        Text(
          LocaleKeys.fair_objectDetails.tr(),
          style: AppTextStyles.body.copyWith(color: c.textSecondary),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.bgMuted,
            borderRadius: BorderRadius.circular(18),
          ),
          child: TextField(
            controller: _text,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLines: null,
            inputFormatters: [
              FilteringTextInputFormatter.singleLineFormatter,
              LengthLimitingTextInputFormatter(
                Objection.maxText,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
              ),
            ],
            cursorColor: c.accentOrange,
            style: AppTextStyles.body.copyWith(color: c.textPrimary),
            decoration: InputDecoration.collapsed(
              hintText: LocaleKeys.fair_objectHint.tr(),
              hintStyle: AppTextStyles.body.copyWith(color: c.textTertiary),
            ),
          ),
        ),
        AppButton(
          label: LocaleKeys.fair_objectSend.tr(),
          kind: AppButtonKind.danger,
          onTap: () => Navigator.of(context).pop(_text.text.trim()),
        ),
        AppButton(
          label: LocaleKeys.common_cancel.tr(),
          kind: AppButtonKind.outlined,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
