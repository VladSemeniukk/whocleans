import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/failure_text.dart';
import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/pressable.dart';
import '../../../core/ui/widgets/talking_pig.dart';
import '../../../gen/locale_keys.gen.dart';
import '../../profile/presentation/widgets/pig_avatar.dart';
import '../../room/domain/entities/room.dart';
import '../../room/presentation/room_cubit.dart';
import '../../room/presentation/widgets/invite_card.dart';

/// Figma `v2-28 Головна · без сусідів`. Whose turn it is today comes with
/// the chores.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onRoom});

  final VoidCallback onRoom;

  @override
  Widget build(BuildContext context) {
    final RoomState(:room, :failure) = context.watch<RoomCubit>().state;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: room == null
            ? Center(
                child: failure == null
                    ? const CircularProgressIndicator()
                    : Text(failure.text, textAlign: TextAlign.center),
              )
            : ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s16,
                  AppSpacing.screen,
                  // Clear of the floating tab bar.
                  AppSpacing.s16 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  Row(
                    spacing: AppSpacing.s12,
                    children: [
                      Expanded(
                        child: Text(room.name, style: AppTextStyles.display),
                      ),
                      _Roommates(room.members, onTap: onRoom),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s32),
                  TalkingPig(
                    room.members.length == 1
                        ? LocaleKeys.home_alone.tr()
                        : LocaleKeys.home_noChores.tr(),
                  ),
                  if (room.members.length == 1) ...[
                    const SizedBox(height: AppSpacing.s24),
                    InviteCard(room),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Figma `Roommates (opens room)`.
class _Roommates extends StatelessWidget {
  const _Roommates(this.members, {required this.onTap});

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
