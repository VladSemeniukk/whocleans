import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../room_cubit.dart';
import '../widgets/share_invite.dart';

/// Figma `v2-20 Запроси сусідів`: right after the room is created.
class InvitePage extends StatelessWidget {
  const InvitePage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final RoomState(:room, :failure) = context.watch<RoomCubit>().state;
    return SetupScaffold(
      background: c.accentSecondarySoft,
      centered: true,
      failure: failure,
      actions: [
        Builder(
          builder: (context) => AppButton(
            label: LocaleKeys.invite_shareCode.tr(),
            onTap: room == null ? null : () => shareInvite(context, room),
          ),
        ),
        AppButton(
          label: LocaleKeys.invite_later.tr(),
          kind: AppButtonKind.text,
          onTap: onDone,
        ),
      ],
      children: [
        if (room != null) ...[
          Text(
            LocaleKeys.invite_title.tr(args: [room.name]),
            textAlign: TextAlign.center,
            style: AppTextStyles.hero,
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            LocaleKeys.invite_details.tr(),
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.s24),
          Assets.images.pigs.hero.svg(height: 180, excludeFromSemantics: true),
          const SizedBox(height: AppSpacing.s24),
          _Code('${room.code}'),
        ],
      ],
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.code);

  final String code;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ComicCard(
        radius: AppRadius.lg,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s8,
          AppSpacing.s8,
          AppSpacing.s8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s12,
          children: [
            Flexible(child: Text(code, style: AppTextStyles.display)),
            IconButton(
              tooltip: LocaleKeys.invite_copy.tr(),
              icon: const Icon(Icons.copy_rounded),
              onPressed: () {
                unawaited(Clipboard.setData(ClipboardData(text: code)));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(LocaleKeys.invite_copied.tr())),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
