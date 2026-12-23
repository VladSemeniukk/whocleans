import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/chore.dart';
import '../../domain/entities/schedule.dart';
import '../chore_action_cubit.dart';
import '../edit/edit_chore_sheet.dart';
import '../save_chore_cubit.dart';
import '../widgets/chore_card.dart';
import '../widgets/chore_icon_tile.dart';
import '../widgets/chore_text.dart';

/// Figma `v2-54 Справи · Усі`.
class AllTab extends StatelessWidget {
  const AllTab({
    super.key,
    required this.board,
    required this.roomId,
    required this.newSaveCubit,
  });

  final ChoreBoard board;
  final String roomId;
  final SaveChoreCubit Function() newSaveCubit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (scheduled, asNeeded) = (
      [
        for (final chore in board.chores)
          if (chore.schedule is! AsNeeded) chore,
      ],
      [
        for (final chore in board.chores)
          if (chore.schedule is AsNeeded) chore,
      ],
    );
    Widget card(Chore chore) => ChoreCard(
      title: chore.title,
      details: _details(context, chore),
      leading: ChoreIconTile(chore.icon),
      trailing: chore.schedule is AsNeeded
          ? _call(context, chore)
          : _Next(board.turnOf(chore)?.name ?? LocaleKeys.wheel_title.tr()),
      onTap: () => unawaited(
        showEditChoreSheet(
          context,
          chore: chore,
          board: board,
          roomId: roomId,
          newCubit: newSaveCubit,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (scheduled.isNotEmpty) ...[
          ChoreSectionTitle(
            LocaleKeys.chores_scheduled.tr(args: ['${scheduled.length}']),
          ),
          ...scheduled.map(card),
        ],
        if (asNeeded.isNotEmpty) ...[
          ChoreSectionTitle(
            LocaleKeys.chores_asNeeded.tr(args: ['${asNeeded.length}']),
          ),
          ...asNeeded.map(card),
        ],
        Text(
          (board.chores.isEmpty
                  ? LocaleKeys.chores_noneDetails
                  : LocaleKeys.chores_editHint)
              .tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.caption.copyWith(
            fontSize: 11,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }

  String _details(BuildContext context, Chore chore) {
    if (chore.isPaused(board.now)) {
      return ChoreText.capital(
        LocaleKeys.chores_paused.tr(
          args: [ChoreText.date(context, chore.pausedUntil!)],
        ),
      );
    }
    if (chore.schedule is! AsNeeded) return ChoreText.schedule(chore.schedule);
    if (chore.dueAt case final due?) {
      return ChoreText.due(
        Turn(chore: chore, due: due.toLocal(), member: board.turnOf(chore)),
        board.now,
      );
    }
    return switch (chore.lastDone) {
      null => LocaleKeys.chores_neverDone.tr(),
      LastDone(:final by, :final at) => switch (board.member(by)?.name) {
        null => LocaleKeys.chores_lastDoneOn.tr(
          args: [ChoreText.ago(at, board.now)],
        ),
        final name => LocaleKeys.chores_lastDone.tr(
          args: [name, ChoreText.ago(at, board.now)],
        ),
      },
    };
  }

  Widget? _call(BuildContext context, Chore chore) {
    if (chore.isPaused(board.now)) return null;
    final c = context.colors;
    if (chore.dueAt != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: c.bgMuted,
          borderRadius: BorderRadius.circular(14),
        ),
        constraints: const BoxConstraints(maxWidth: 130),
        child: Text(
          board.turnOf(chore) == null
              ? LocaleKeys.wheel_decides.tr()
              : LocaleKeys.chores_waiting.tr(args: [board.turnOf(chore)!.name]),
          style: AppTextStyles.label.copyWith(
            fontSize: 12,
            color: c.textSecondary,
          ),
        ),
      );
    }
    final running = context.watch<ChoreActionCubit>().state.isRunning(chore);
    return Semantics(
      container: true,
      button: true,
      child: Pressable(
        onTap: running
            ? null
            : () => unawaited(
                context.read<ChoreActionCubit>().call(
                  roomId: roomId,
                  chore: chore,
                ),
              ),
        child: Opacity(
          opacity: running ? 0.5 : 1,
          child: Container(
            margin: const EdgeInsets.only(bottom: 3),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            constraints: const BoxConstraints(maxWidth: 130),
            decoration: BoxDecoration(
              color: c.accentPrimary,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.outline, width: 2),
              boxShadow: [
                BoxShadow(color: c.outline, offset: const Offset(0, 3)),
              ],
            ),
            child: Text(
              LocaleKeys.chores_call.tr(),
              style: AppTextStyles.label.copyWith(color: c.textOnAccent),
            ),
          ),
        ),
      ),
    );
  }
}

class _Next extends StatelessWidget {
  const _Next(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 110),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          LocaleKeys.chores_next.tr(),
          style: AppTextStyles.caption.copyWith(
            fontSize: 10,
            color: context.colors.textSecondary,
          ),
        ),
        Text(name, textAlign: TextAlign.end, style: AppTextStyles.label),
      ],
    ),
  );
}
