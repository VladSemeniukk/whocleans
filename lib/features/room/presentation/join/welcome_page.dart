import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../room_cubit.dart';

/// Figma `v2-23 Ласкаво просимо`: right after joining.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final room = context.watch<RoomCubit>().state.room;
    return SetupScaffold(
      centered: true,
      actions: [AppButton(label: LocaleKeys.welcome_go.tr(), onTap: onDone)],
      children: [
        Assets.images.pigs.mop.svg(height: 260, excludeFromSemantics: true),
        const SizedBox(height: AppSpacing.s24),
        Text(
          LocaleKeys.welcome_title.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.hero,
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          room?.name ?? '',
          textAlign: TextAlign.center,
          style: AppTextStyles.title,
        ),
      ],
    );
  }
}
