import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/app_sheet.dart';
import '../../../../gen/locale_keys.gen.dart';

/// A sheet for one property of a chore. Gives a record, so that a chosen
/// `null` is not the same as a closed sheet.
Future<(T,)?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required T value,
  required Widget Function(T value, ValueChanged<T> onChanged) builder,
}) => showAppSheet<(T,)>(
  context,
  builder: (_) => _PickerSheet(title: title, value: value, builder: builder),
);

class _PickerSheet<T> extends StatefulWidget {
  const _PickerSheet({
    required this.title,
    required this.value,
    required this.builder,
  });

  final String title;
  final T value;
  final Widget Function(T value, ValueChanged<T> onChanged) builder;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  late T _value = widget.value;

  @override
  Widget build(BuildContext context) => AppSheet(
    spacing: AppSpacing.s16,
    children: [
      Text(widget.title, style: AppTextStyles.title.copyWith(fontSize: 28)),
      widget.builder(_value, (value) => setState(() => _value = value)),
      AppButton(
        label: LocaleKeys.common_done.tr(),
        onTap: () => Navigator.of(context).pop((_value,)),
      ),
    ],
  );
}
