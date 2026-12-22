import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/submit_cubit.dart';
import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/setup_scaffold.dart';
import '../../../gen/assets.gen.dart';
import '../../../gen/locale_keys.gen.dart';
import 'sign_in_cubit.dart';

/// Figma `v2-16 Вхід`. The Apple button and the terms come with the store
/// release.
class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BlocBuilder<SignInCubit, SubmitState>(
      builder: (context, state) => SetupScaffold(
        centered: true,
        failure: state.failure,
        actions: [
          AppButton(
            label: LocaleKeys.signIn_google.tr(),
            kind: AppButtonKind.outlined,
            icon: Assets.images.google.image(
              width: 24,
              height: 24,
              excludeFromSemantics: true,
            ),
            busy: state.busy,
            onTap: context.read<SignInCubit>().signIn,
          ),
        ],
        children: [
          Assets.images.pigs.hero.svg(height: 240, excludeFromSemantics: true),
          const SizedBox(height: AppSpacing.s24),
          Text(
            LocaleKeys.signIn_title.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.hero,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            LocaleKeys.signIn_details.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
