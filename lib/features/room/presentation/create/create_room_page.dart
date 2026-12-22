import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/room.dart';
import 'create_room_cubit.dart';

/// The name from Figma `v2-19 Справи кімнати`. The templates and the chores
/// of the room come in the next MVP stage.
class CreateRoomPage extends StatefulWidget {
  const CreateRoomPage({super.key, required this.me, required this.onBack});

  final Profile me;
  final VoidCallback onBack;

  @override
  State<CreateRoomPage> createState() => _CreateRoomPageState();
}

class _CreateRoomPageState extends State<CreateRoomPage> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _create() => context.read<CreateRoomCubit>().create(
    name: _name.text,
    me: widget.me,
    chores: const [],
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<CreateRoomCubit>().state;
    return SetupScaffold(
      onBack: widget.onBack,
      failure: state.failure,
      actions: [
        ValueListenableBuilder(
          valueListenable: _name,
          builder: (context, name, _) => AppButton(
            label: LocaleKeys.createRoom_create.tr(),
            kind: AppButtonKind.accent,
            busy: state.busy,
            onTap: name.text.trim().isEmpty ? null : _create,
          ),
        ),
      ],
      children: [
        Text(LocaleKeys.createRoom_title.tr(), style: AppTextStyles.hero),
        const SizedBox(height: AppSpacing.s8),
        Text(
          LocaleKeys.createRoom_details.tr(),
          style: AppTextStyles.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s24),
        TextField(
          controller: _name,
          autofocus: true,
          autocorrect: false,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            LengthLimitingTextInputFormatter(
              Room.maxName,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
            ),
          ],
          cursorColor: c.accentOrange,
          style: AppTextStyles.title.copyWith(color: c.textPrimary),
          decoration: InputDecoration(
            filled: true,
            fillColor: c.bgMuted,
            contentPadding: const EdgeInsets.all(AppSpacing.s16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            hintText: LocaleKeys.createRoom_nameHint.tr(),
            hintStyle: AppTextStyles.title.copyWith(color: c.textTertiary),
          ),
        ),
      ],
    );
  }
}
