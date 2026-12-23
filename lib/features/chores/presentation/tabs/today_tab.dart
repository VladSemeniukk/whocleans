import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/pig_scene.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/chore.dart';
import '../../domain/entities/done_chore.dart';
import '../widgets/asks.dart';
import '../widgets/chore_card.dart';
import '../widgets/chore_text.dart';
import '../widgets/points.dart';
import '../widgets/turn_card.dart';

/// Figma `v2-08 Справи`, and `v2-27 Справи · порожньо` when nothing is left.
class TodayTab extends StatelessWidget {
  const TodayTab({
    super.key,
    required this.board,
    required this.roomId,
    required this.onAdd,
    required this.onWheel,
    required this.onSwap,
    required this.onEdit,
    required this.onSwapAsk,
    required this.onOffer,
    required this.onEntry,
  });

  final ChoreBoard board;
  final String roomId;
  final VoidCallback onAdd;
  final void Function(Chore chore) onWheel;
  final void Function(Turn turn) onSwap;
  final void Function(Chore chore) onEdit;
  final void Function(SwapAsk ask) onSwapAsk;
  final void Function(Chore chore) onOffer;
  final void Function(DoneChore entry) onEntry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget turn(Turn turn) => TurnCard(
      turn,
      board: board,
      roomId: roomId,
      onWheel: onWheel,
      onSwap: onSwap,
      onEdit: onEdit,
    );
    Widget title(String key, int count, [Color? color]) =>
        ChoreSectionTitle(key.tr(args: ['$count']), color: color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (board.hasAsks)
          Asks(board, onSwap: onSwapAsk, onOffer: onOffer, onEntry: onEntry),
        if (board.today.isEmpty) ..._empty(context),
        if (board.overdue.isNotEmpty) ...[
          title(
            LocaleKeys.chores_overdue,
            board.overdue.length,
            c.statusDanger,
          ),
          ...board.overdue.map(turn),
        ],
        if (board.mine.isNotEmpty) ...[
          title(LocaleKeys.chores_mine, board.mine.length, c.textPrimary),
          ...board.mine.map(turn),
          Text(
            LocaleKeys.chores_swipeHint.tr(),
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              color: c.textSecondary,
            ),
          ),
        ],
        if (board.undecided.isNotEmpty) ...[
          title(
            LocaleKeys.chores_forWheel,
            board.undecided.length,
            c.textPrimary,
          ),
          ...board.undecided.map(turn),
        ],
        if (board.neighbours.isNotEmpty) ...[
          title(
            LocaleKeys.chores_neighbours,
            board.neighbours.length,
            c.textPrimary,
          ),
          ...board.neighbours.map(turn),
        ],
        if (board.doneLately.isNotEmpty) ...[
          title(LocaleKeys.chores_doneToday, board.doneLately.length),
          for (final entry in board.doneLately)
            DoneCard(entry, board: board, onTap: () => onEntry(entry)),
        ],
      ],
    );
  }

  List<Widget> _empty(BuildContext context) {
    final c = context.colors;
    final none = board.chores.isEmpty;
    final tomorrow = board.ahead(1);
    return [
      const SizedBox(height: AppSpacing.s12),
      PigScene(
        pig: Assets.images.pigs.asleep,
        text: LocaleKeys.chores_emptyBubble.tr(),
        blob: c.accentHighlight.withValues(alpha: 0.4),
      ),
      Text(
        (none ? LocaleKeys.chores_noneTitle : LocaleKeys.chores_emptyTitle)
            .tr(),
        textAlign: TextAlign.center,
        style: AppTextStyles.title.copyWith(fontSize: 30),
      ),
      Text(
        (none ? LocaleKeys.chores_noneDetails : LocaleKeys.chores_emptyDetails)
            .tr(),
        textAlign: TextAlign.center,
        style: AppTextStyles.body.copyWith(
          fontSize: 15,
          color: c.textSecondary,
        ),
      ),
      if (tomorrow.isNotEmpty) ...[
        ChoreSectionTitle(LocaleKeys.chores_tomorrow.tr()),
        for (final turn in tomorrow)
          ChoreCard(
            title: turn.chore.title,
            details:
                '${ChoreText.who(turn, board.myId)}'
                ' · ${ChoreText.due(turn, board.now)}',
            leading: TurnAvatar(turn),
            trailing: PointsBadge(turn.chore.shownPoints),
          ),
      ],
      if (board.doneToday.isEmpty)
        Center(
          child: AppButton(
            label: LocaleKeys.chores_addFirst.tr(),
            kind: AppButtonKind.accent,
            hug: true,
            onTap: onAdd,
          ),
        ),
    ];
  }
}
