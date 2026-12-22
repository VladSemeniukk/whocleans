import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/result/failure.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../domain/entities/room.dart';

/// Figma `v2-22 Превʼю кімнати`: is this the right room?
class RoomPreview extends StatelessWidget {
  const RoomPreview({
    super.key,
    required this.room,
    required this.busy,
    required this.onJoin,
    required this.onNotMine,
    this.failure,
  });

  final Room room;
  final bool busy;
  final VoidCallback onJoin;
  final VoidCallback onNotMine;
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SetupScaffold(
      centered: true,
      failure: failure,
      actions: [
        AppButton(
          label: LocaleKeys.joinRoom_join.tr(),
          kind: AppButtonKind.accent,
          busy: busy,
          onTap: room.isFull ? null : onJoin,
        ),
        AppButton(
          label: LocaleKeys.joinRoom_notMine.tr(),
          kind: AppButtonKind.text,
          onTap: busy ? null : onNotMine,
        ),
      ],
      children: [
        Text(
          LocaleKeys.joinRoom_invites.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyStrong.copyWith(color: c.textSecondary),
        ),
        Text(room.name, textAlign: TextAlign.center, style: AppTextStyles.hero),
        const SizedBox(height: AppSpacing.s24),
        ComicCard(
          color: c.accentSecondarySoft,
          radius: AppRadius.xl,
          raised: true,
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            spacing: AppSpacing.s16,
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  for (final member in room.members)
                    PigAvatar(member.pig, size: 64),
                ],
              ),
              Text(
                room.members.map((member) => member.name).join(', '),
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyStrong,
              ),
              Text(
                room.isFull
                    ? LocaleKeys.joinRoom_full.tr()
                    : LocaleKeys.joinRoom_alreadyHere.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
