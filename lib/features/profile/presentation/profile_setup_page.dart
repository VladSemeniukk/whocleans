import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/pressable.dart';
import '../../../core/ui/widgets/setup_scaffold.dart';
import '../../../core/ui/widgets/talking_pig.dart';
import '../../../gen/locale_keys.gen.dart';
import '../../auth/domain/entities/auth_user.dart';
import '../domain/entities/pig.dart';
import '../domain/entities/profile.dart';
import 'profile_setup_cubit.dart';
import 'widgets/pig_avatar.dart';

/// Figma `v2-17 Імʼя та образ`.
class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({
    super.key,
    required this.user,
    required this.onSignOut,
  });

  final AuthUser user;

  /// The way back: another Google account.
  final VoidCallback onSignOut;

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  late final _name = TextEditingController(
    text: Profile.suggestName(widget.user.displayName),
  );
  var _pig = Pig.plain;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => context.read<ProfileSetupCubit>().save(
    userId: widget.user.id,
    name: _name.text,
    pig: _pig,
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<ProfileSetupCubit>().state;
    return SetupScaffold(
      onBack: widget.onSignOut,
      failure: state.failure,
      actions: [
        ValueListenableBuilder(
          valueListenable: _name,
          builder: (context, name, _) => AppButton(
            label: LocaleKeys.common_next.tr(),
            busy: state.busy,
            onTap: name.text.trim().isEmpty ? null : _save,
          ),
        ),
      ],
      children: [
        TalkingPig(LocaleKeys.profile_question.tr()),
        const SizedBox(height: AppSpacing.s32),
        Text(
          LocaleKeys.profile_name.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.label.copyWith(color: c.textSecondary),
        ),
        TextField(
          controller: _name,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          inputFormatters: [
            LengthLimitingTextInputFormatter(
              Profile.maxName,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
            ),
          ],
          cursorColor: c.accentOrange,
          style: AppTextStyles.hero.copyWith(color: c.textPrimary),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: LocaleKeys.profile_nameHint.tr(),
            hintStyle: AppTextStyles.hero.copyWith(color: c.borderDefault),
          ),
        ),
        const SizedBox(height: AppSpacing.s32),
        Text(
          LocaleKeys.profile_pig.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyStrong,
        ),
        const SizedBox(height: AppSpacing.s12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.s8,
          children: [
            for (final (i, pig) in Pig.values.indexed)
              Flexible(
                child: _PigChoice(
                  pig: pig,
                  label: LocaleKeys.profile_pigNumber.tr(args: ['${i + 1}']),
                  selected: pig == _pig,
                  onTap: () => setState(() => _pig = pig),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PigChoice extends StatelessWidget {
  const _PigChoice({
    required this.pig,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Pig pig;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.9,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? context.colors.accentOrange
                  : Colors.transparent,
              width: 4,
            ),
          ),
          child: PigAvatar(pig, size: 68),
        ),
      ),
    );
  }
}
