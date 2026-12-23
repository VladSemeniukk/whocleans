import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';

/// Two buttons side by side, or one under the other when the text is so
/// large that they would break their words.
class ButtonPair extends StatelessWidget {
  const ButtonPair(this.first, this.second, {super.key, this.equal = true});

  final Widget first;
  final Widget second;

  /// Otherwise [second] is as wide as its text.
  final bool equal;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) > 1.5
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [first, second],
        )
      : Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(child: first),
            if (equal) Expanded(child: second) else second,
          ],
        );
}
