import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/wheel_icon.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/chore.dart';
import '../../domain/entities/done_chore.dart';
import '../chore_action_cubit.dart';
import 'chore_card.dart';
import 'chore_text.dart';
import 'do_chore_sheet.dart';
import 'points.dart';

/// A chore of today with whose turn it is. A swipe to the right or a tap
/// marks it as done, also for a neighbour.
class TurnCard extends StatelessWidget {
  const TurnCard(
    this.turn, {
    super.key,
    required this.board,
    required this.roomId,
    required this.onWheel,
    required this.onSwap,
    required this.onEdit,
  });

  final Turn turn;
  final ChoreBoard board;
  final String roomId;

  /// Opens the wheel for a chore that waits for it.
  final void Function(Chore chore) onWheel;
  final void Function(Turn turn) onSwap;
  final void Function(Chore chore) onEdit;

  bool get _mine => turn.member?.id == board.myId;

  void _complete(ChoreActionCubit cubit) {
    unawaited(HapticFeedback.mediumImpact());
    unawaited(
      cubit.complete(roomId: roomId, chore: turn.chore, userId: board.myId),
    );
  }

  Future<void> _ask(BuildContext context) async {
    // The card is gone if a neighbour does the chore while the sheet is open.
    final cubit = context.read<ChoreActionCubit>();
    final answer = await showDoChoreSheet(
      context,
      turn: turn,
      mine: _mine,
      now: board.now,
      canSwap: board.canSwap(turn),
    );
    switch (answer) {
      case DoChoreAnswer.done:
        _complete(cubit);
      case DoChoreAnswer.spin:
        onWheel(turn.chore);
      case DoChoreAnswer.swap:
        onSwap(turn);
      case DoChoreAnswer.edit:
        onEdit(turn.chore);
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final late = board.isOverdue(turn);
    final running = context.select<ChoreActionCubit, bool>(
      (cubit) => cubit.state.isRunning(turn.chore),
    );
    final due = ChoreText.due(turn, board.now);
    final swap = ChoreText.swap(turn, board);
    return Dismissible(
      key: ValueKey(turn.chore.id),
      direction: running ? DismissDirection.none : DismissDirection.startToEnd,
      dismissThresholds: const {DismissDirection.startToEnd: 0.35},
      // The card comes back; the list changes once the server has it.
      confirmDismiss: (_) async {
        _complete(context.read<ChoreActionCubit>());
        return false;
      },
      background: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: c.accentSecondary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.outline, width: 2),
        ),
        child: Text(
          LocaleKeys.chores_swipeDone.tr(),
          style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
        ),
      ),
      child: ChoreCard(
        title: turn.chore.title,
        details:
            _mine && !late && !turn.spun && !turn.chore.isUnpaid && swap == null
            ? due
            : [
                ChoreText.who(turn, board.myId),
                if (turn.spun) ...[
                  LocaleKeys.wheel_byWheel.tr(),
                  if (board.leftOut(turn.chore) case final out
                      when out.isNotEmpty)
                    LocaleKeys.fair_without.tr(args: [ChoreText.names(out)]),
                ],
                ?swap,
                due,
                if (turn.chore.isUnpaid)
                  (turn.chore.offer == null
                          ? LocaleKeys.fair_noPoints
                          : LocaleKeys.fair_pending)
                      .tr(),
              ].join(' · '),
        look: late ? ChoreCardLook.late : ChoreCardLook.plain,
        leading: TurnAvatar(turn),
        trailing: running
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            : PointsBadge(turn.chore.shownPoints, pending: turn.chore.isUnpaid),
        onTap: running ? null : () => unawaited(_ask(context)),
      ),
    );
  }
}

/// Who does it, or the wheel until it decides.
class TurnAvatar extends StatelessWidget {
  const TurnAvatar(this.turn, {super.key});

  final Turn turn;

  @override
  Widget build(BuildContext context) => switch (turn.member) {
    null => const WheelIcon(size: 40),
    final member => PigAvatar(member.pig, size: 40),
  };
}

/// A chore somebody did lately, and whether it counts already.
class DoneCard extends StatelessWidget {
  const DoneCard(
    this.entry, {
    super.key,
    required this.board,
    required this.onTap,
  });

  final DoneChore entry;
  final ChoreBoard board;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final member = board.member(entry.by);
    final name = entry.by == board.myId
        ? LocaleKeys.chores_you.tr()
        : member?.name;
    final status = board.statusOf(entry);
    final state = switch (status) {
      DoneStatus.waiting => LocaleKeys.fair_waiting.tr(
        args: [ChoreText.clock(entry.countsAt)],
      ),
      DoneStatus.disputed => LocaleKeys.fair_disputed.tr(
        args: [ChoreText.clock(entry.objection!.closesAt)],
      ),
      DoneStatus.counted when entry.points == 0 =>
        LocaleKeys.fair_noPoints.tr(),
      DoneStatus.counted => LocaleKeys.chores_counted.tr(),
      DoneStatus.rejected => LocaleKeys.fair_rejected.tr(),
    };
    return ChoreCard(
      title: entry.title,
      details: name == null ? state : '$name · $state',
      look: switch (status) {
        DoneStatus.waiting => ChoreCardLook.waiting,
        DoneStatus.counted => ChoreCardLook.done,
        DoneStatus.disputed => ChoreCardLook.mine,
        DoneStatus.rejected => ChoreCardLook.late,
      },
      leading: member == null ? null : PigAvatar(member.pig, size: 40),
      trailing: entry.points == 0
          ? null
          : PointsBadge(
              entry.points,
              done: status == DoneStatus.counted,
              pending: status != DoneStatus.counted,
            ),
      onTap: onTap,
    );
  }
}
