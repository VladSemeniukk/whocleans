import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../../room/domain/entities/room.dart';

/// Figma `Roommates (opens room)`.
class Roommates extends StatelessWidget {
  const Roommates(this.members, {super.key, required this.onTap});

  final List<Member> members;
  final VoidCallback onTap;

  static const _shown = 3;
  static const _step = 24.0;
  static const _size = 40.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pigs = members.take(_shown).toList();
    return Semantics(
      container: true,
      button: true,
      label: LocaleKeys.room_members.tr(args: ['${members.length}']),
      child: Pressable(
        onTap: onTap,
        scale: 0.95,
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
            decoration: BoxDecoration(
              color: c.bgSurface,
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: c.outline, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s8,
              children: [
                SizedBox(
                  width: _size + _step * (pigs.length - 1),
                  height: _size,
                  child: Stack(
                    children: [
                      for (final (i, member) in pigs.indexed)
                        Positioned(
                          left: i * _step,
                          child: PigAvatar(member.pig, size: _size),
                        ),
                    ],
                  ),
                ),
                Text('${members.length}', style: AppTextStyles.label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
