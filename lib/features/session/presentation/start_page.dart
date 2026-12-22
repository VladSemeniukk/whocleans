import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/failure_text.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/setup_scaffold.dart';
import '../../../gen/assets.gen.dart';
import '../../../gen/locale_keys.gen.dart';
import 'session_cubit.dart';
import 'session_state.dart';

/// While the app finds out who is using it.
class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SessionCubit>().state;
    return SetupScaffold(
      centered: true,
      actions: [
        if (state is SessionFailed)
          AppButton(
            label: LocaleKeys.common_retry.tr(),
            onTap: context.read<SessionCubit>().retry,
          ),
      ],
      children: [
        Assets.images.pigs.hero.svg(height: 200, excludeFromSemantics: true),
        const SizedBox(height: AppSpacing.s24),
        if (state is SessionFailed)
          Text(
            state.failure.text,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
      ],
    );
  }
}
