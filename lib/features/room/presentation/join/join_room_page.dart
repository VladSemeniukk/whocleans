import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/room_code.dart';
import '../widgets/code_field.dart';
import 'join_room_cubit.dart';
import 'room_preview.dart';

/// The code from Figma `v2-21` with its error (`v2-41`), then the room
/// behind it (`v2-22`).
class JoinRoomPage extends StatefulWidget {
  const JoinRoomPage({super.key, required this.me, required this.onBack});

  final Profile me;
  final VoidCallback onBack;

  @override
  State<JoinRoomPage> createState() => _JoinRoomPageState();
}

class _JoinRoomPageState extends State<JoinRoomPage> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _find() {
    if (RoomCode.tryParse(_code.text) case final code?) {
      FocusScope.of(context).unfocus();
      unawaited(context.read<JoinRoomCubit>().find(code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cubit = context.read<JoinRoomCubit>();
    final state = context.watch<JoinRoomCubit>().state;
    if (state.room case final room?) {
      return RoomPreview(
        room: room,
        failure: state.failure,
        busy: state.status != JoinRoomStatus.found,
        onJoin: () => cubit.join(widget.me),
        onNotMine: () {
          _code.clear();
          cubit.enterAgain();
        },
      );
    }
    final wrong = state.status == JoinRoomStatus.notFound;
    return SetupScaffold(
      onBack: widget.onBack,
      failure: state.failure,
      actions: [
        ValueListenableBuilder(
          valueListenable: _code,
          builder: (context, code, _) => AppButton(
            label: LocaleKeys.joinRoom_find.tr(),
            kind: AppButtonKind.accent,
            busy: state.status == JoinRoomStatus.searching,
            onTap: RoomCode.tryParse(code.text) == null || wrong ? null : _find,
          ),
        ),
      ],
      children: [
        Center(
          child: Container(
            width: 150,
            height: 150,
            padding: const EdgeInsets.all(AppSpacing.s8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.accentTertiarySoft,
            ),
            child:
                (wrong ? Assets.images.pigs.surprised : Assets.images.pigs.hero)
                    .svg(excludeFromSemantics: true),
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        Text(
          wrong
              ? LocaleKeys.joinRoom_notFound.tr()
              : LocaleKeys.joinRoom_title.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.display,
        ),
        const SizedBox(height: AppSpacing.s8),
        Semantics(
          liveRegion: wrong,
          child: Text(
            wrong
                ? LocaleKeys.joinRoom_notFoundDetails.tr()
                : LocaleKeys.joinRoom_details.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: c.textSecondary),
          ),
        ),
        const SizedBox(height: AppSpacing.s24),
        CodeField(
          controller: _code,
          wrong: wrong,
          onChanged: (_) {
            if (wrong) cubit.enterAgain();
          },
        ),
      ],
    );
  }
}
