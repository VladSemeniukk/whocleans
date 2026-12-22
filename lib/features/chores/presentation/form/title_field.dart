import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../domain/entities/chore.dart';

/// The name of a chore, without a frame of its own.
class ChoreTitleField extends StatelessWidget {
  const ChoreTitleField({
    super.key,
    required this.controller,
    this.hint,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String? hint;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextField(
      controller: controller,
      autofocus: autofocus,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      // A long name goes on to the next line.
      maxLines: null,
      inputFormatters: [
        FilteringTextInputFormatter.singleLineFormatter,
        LengthLimitingTextInputFormatter(
          ChoreDraft.maxTitle,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
        ),
      ],
      cursorColor: c.accentOrange,
      style: AppTextStyles.title.copyWith(color: c.textPrimary),
      decoration: InputDecoration.collapsed(
        hintText: hint,
        hintStyle: AppTextStyles.title.copyWith(color: c.textTertiary),
      ),
    );
  }
}
