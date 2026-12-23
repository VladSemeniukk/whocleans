import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/setup_scaffold.dart';
import '../../../gen/locale_keys.gen.dart';
import 'widgets/dirty_kitchen.dart';

/// Figma `v2-01 Хто там?`.
class WhoPage extends StatelessWidget {
  const WhoPage({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => SetupScaffold(
    step: 1 / 3,
    stretched: true,
    actions: [AppButton(label: LocaleKeys.onboarding_look.tr(), onTap: onNext)],
    children: [
      // A larger text would break the words.
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 2,
        child: Text(
          LocaleKeys.onboarding_whoTitle.tr(),
          style: AppTextStyles.hero,
        ),
      ),
      const SizedBox(height: AppSpacing.s12),
      Text(
        LocaleKeys.onboarding_whoDetails.tr(),
        style: AppTextStyles.body.copyWith(
          fontSize: 15,
          color: context.colors.textSecondary,
        ),
      ),
      const SizedBox(height: AppSpacing.s20),
      const Expanded(child: DirtyKitchen()),
    ],
  );
}
