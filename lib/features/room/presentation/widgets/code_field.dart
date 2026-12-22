import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/room_code.dart';

/// Figma `Code cells`: six cells over one invisible text field, so typing,
/// deleting and pasting work as everywhere.
class CodeField extends StatelessWidget {
  const CodeField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.focusNode,
    this.wrong = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;

  /// Red cells: there is no such room.
  final bool wrong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      children: [
        ExcludeSemantics(
          child: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.s8,
              children: [
                for (var i = 0; i < RoomCode.length; i++) ...[
                  if (i == 3)
                    Text(
                      '–',
                      style: AppTextStyles.title.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  Flexible(
                    child: _Cell(
                      letter: i < value.text.length ? value.text[i] : '',
                      current: i == value.text.length,
                      wrong: wrong,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: Semantics(
            label: LocaleKeys.joinRoom_code.tr(),
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              onChanged: onChanged,
              autocorrect: false,
              enableSuggestions: false,
              showCursor: false,
              expands: true,
              maxLines: null,
              keyboardType: TextInputType.visiblePassword,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: const [_CodeFormatter()],
              style: const TextStyle(color: Colors.transparent),
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
        ),
      ],
    );
  }
}

class _CodeFormatter extends TextInputFormatter {
  const _CodeFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = RoomCode.clean(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.letter,
    required this.current,
    required this.wrong,
  });

  final String letter;
  final bool current;
  final bool wrong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final line = wrong
        ? c.statusDanger
        : current
        ? c.accentOrange
        : c.outline;
    return Container(
      constraints: const BoxConstraints(maxWidth: 44),
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: line, width: 2),
        boxShadow: [BoxShadow(color: line, offset: const Offset(0, 3))],
      ),
      child: FittedBox(child: Text(letter, style: AppTextStyles.title)),
    );
  }
}
