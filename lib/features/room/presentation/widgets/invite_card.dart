import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/room.dart';
import 'share_invite.dart';

/// Figma `Invite card`, with the pig in place of the QR code.
class InviteCard extends StatelessWidget {
  const InviteCard(this.room, {super.key});

  final Room room;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ComicCard(
      color: c.accentSecondarySoft,
      child: Row(
        spacing: AppSpacing.s16,
        children: [
          Assets.images.pigs.hero.svg(
            width: 76,
            height: 76,
            excludeFromSemantics: true,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Text(LocaleKeys.invite_card.tr(), style: AppTextStyles.heading),
                Text(
                  LocaleKeys.invite_code.tr(args: ['${room.code}']),
                  style: AppTextStyles.label.weight(FontWeight.w700),
                ),
                Builder(
                  builder: (context) => Semantics(
                    container: true,
                    button: true,
                    child: Pressable(
                      onTap: () => shareInvite(context, room),
                      child: Container(
                        margin: const EdgeInsets.only(top: AppSpacing.s4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: c.bgInverse,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          LocaleKeys.invite_share.tr(),
                          style: AppTextStyles.label.copyWith(
                            color: c.textOnAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
