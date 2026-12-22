import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import 'room_template.dart';

/// Figma `Template card`.
class TemplateCard extends StatelessWidget {
  const TemplateCard(
    this.template, {
    super.key,
    required this.selected,
    required this.onTap,
  });

  final RoomTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pigs = Assets.images.pigs;
    final (title, details, color, text, pig) = switch (template) {
      RoomTemplate.dorm => (
        LocaleKeys.templates_dorm,
        LocaleKeys.templates_dormDetails,
        c.accentOrange,
        c.textOnAccent,
        pigs.mop,
      ),
      RoomTemplate.flat => (
        LocaleKeys.templates_flat,
        LocaleKeys.templates_flatDetails,
        c.accentSecondary,
        c.textPrimary,
        pigs.hero,
      ),
      RoomTemplate.family => (
        LocaleKeys.templates_family,
        LocaleKeys.templates_familyDetails,
        c.accentTertiaryMuted,
        c.textPrimary,
        pigs.scarf,
      ),
    };
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Pressable(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ComicCard(
              color: color,
              radius: 26,
              raised: selected,
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 112),
                child: Row(
                  spacing: AppSpacing.s8,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          Text(
                            title.tr(),
                            style: AppTextStyles.title.copyWith(
                              fontSize: 30,
                              color: text,
                            ),
                          ),
                          Text(
                            details.tr(),
                            style: AppTextStyles.label
                                .weight(FontWeight.w700)
                                .copyWith(color: text),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: c.bgMuted,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              LocaleKeys.templates_count.plural(
                                template.chores().length,
                              ),
                              style: AppTextStyles.tab.weight(FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                    pig.svg(height: 120, excludeFromSemantics: true),
                  ],
                ),
              ),
            ),
            if (selected)
              Positioned(
                right: -6,
                top: -8,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.bgInverse,
                    border: Border.all(color: c.bgSurface, width: 2),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: c.textOnAccent,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
