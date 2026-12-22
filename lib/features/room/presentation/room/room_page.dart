import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/failure_text.dart';
import '../../../../core/ui/submit_cubit.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../domain/entities/room.dart';
import '../room_cubit.dart';
import '../widgets/invite_card.dart';
import 'leave_room_cubit.dart';

/// Figma `v2-07 Кімната`. The points and the rules of the room come with
/// the chores.
class RoomPage extends StatelessWidget {
  const RoomPage({super.key, required this.myId, required this.onSignOut});

  final String myId;
  final VoidCallback onSignOut;

  Future<void> _confirmLeave(BuildContext context, Room room) async {
    final cubit = context.read<LeaveRoomCubit>();
    final last = room.members.length == 1;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(LocaleKeys.room_leaveTitle.tr()),
        content: Text(
          last
              ? LocaleKeys.room_leaveLast.tr()
              : LocaleKeys.room_leaveDetails.tr(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(LocaleKeys.common_cancel.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: context.colors.statusDanger,
            ),
            child: Text(LocaleKeys.room_leave.tr()),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await cubit.leave(roomId: room.id, userId: myId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final RoomState(:room, :failure) = context.watch<RoomCubit>().state;
    final leaving = context.watch<LeaveRoomCubit>().state;
    return BlocListener<LeaveRoomCubit, SubmitState>(
      listener: (context, state) {
        if (state.failure case final failure?) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(failure.text)));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(room?.name ?? '')),
        body: room == null
            ? Center(
                child: failure == null
                    ? const CircularProgressIndicator()
                    : Text(failure.text, textAlign: TextAlign.center),
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  InviteCard(room),
                  const SizedBox(height: AppSpacing.s24),
                  Text(
                    LocaleKeys.room_members.tr(
                      args: ['${room.members.length}'],
                    ),
                    style: AppTextStyles.heading,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  ComicCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, member) in room.members.indexed) ...[
                          if (i > 0) Divider(height: 1, color: c.borderDefault),
                          _MemberRow(
                            member: member,
                            me: member.id == myId,
                            admin: member.id == room.ownerId,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  TextButton(
                    onPressed: leaving.busy
                        ? null
                        : () => unawaited(_confirmLeave(context, room)),
                    style: TextButton.styleFrom(
                      foregroundColor: c.statusDanger,
                    ),
                    child: Text(LocaleKeys.room_leave.tr()),
                  ),
                  TextButton(
                    onPressed: onSignOut,
                    style: TextButton.styleFrom(
                      foregroundColor: c.textSecondary,
                    ),
                    child: Text(LocaleKeys.common_signOut.tr()),
                  ),
                ],
              ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.me,
    required this.admin,
  });

  final Member member;
  final bool me;
  final bool admin;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          PigAvatar(member.pig),
          Expanded(
            child: Text(
              me ? LocaleKeys.room_me.tr(args: [member.name]) : member.name,
              style: AppTextStyles.bodyStrong,
            ),
          ),
          if (admin)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: c.accentHighlight,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                LocaleKeys.room_admin.tr(),
                style: AppTextStyles.tab.weight(FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }
}
