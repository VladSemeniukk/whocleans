import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../core/ui/widgets/title_text.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../core/ui/widgets/talking_pig.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';

/// Figma `v2-10 Що робимо?`. Joining is by code only: no QR in the MVP.
class RoomChoicePage extends StatelessWidget {
  const RoomChoicePage({
    super.key,
    required this.onCreate,
    required this.onJoin,
    required this.onSignOut,
  });

  final VoidCallback onCreate;
  final VoidCallback onJoin;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SetupScaffold(
      actions: [
        AppButton(
          label: LocaleKeys.common_signOut.tr(),
          kind: AppButtonKind.text,
          onTap: onSignOut,
        ),
      ],
      children: [
        TalkingPig(
          LocaleKeys.roomChoice_title.tr(),
          details: LocaleKeys.roomChoice_details.tr(),
        ),
        const SizedBox(height: AppSpacing.s24),
        _Choice(
          color: c.accentOrange,
          tag: LocaleKeys.roomChoice_createTag.tr(),
          title: LocaleKeys.roomChoice_create.tr(),
          details: LocaleKeys.roomChoice_createDetails.tr(),
          picture: Assets.images.pigs.mop.svg(excludeFromSemantics: true),
          onTap: onCreate,
        ),
        const SizedBox(height: AppSpacing.s16),
        _Choice(
          color: c.accentSecondary,
          tag: LocaleKeys.roomChoice_joinTag.tr(),
          title: LocaleKeys.roomChoice_join.tr(),
          details: LocaleKeys.roomChoice_joinDetails.tr(),
          picture: Assets.images.pigs.hero.svg(excludeFromSemantics: true),
          onTap: onJoin,
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.color,
    required this.tag,
    required this.title,
    required this.details,
    required this.picture,
    required this.onTap,
  });

  final Color color;
  final String tag;
  final String title;
  final String details;
  final Widget picture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: true,
      child: Pressable(
        onTap: onTap,
        child: ComicCard(
          color: color,
          radius: AppRadius.xl,
          padding: const EdgeInsets.all(AppSpacing.s20),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: c.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: c.outline, width: 1.5),
                      ),
                      child: Text(
                        tag,
                        style: AppTextStyles.tab.weight(FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    TitleText(
                      title,
                      style: AppTextStyles.display.copyWith(height: 0.95),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      details,
                      style: AppTextStyles.label.weight(FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.bgInverse,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: c.textOnAccent,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 120, child: picture),
            ],
          ),
        ),
      ),
    );
  }
}
