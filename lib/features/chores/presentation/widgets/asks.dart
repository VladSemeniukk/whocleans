import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/chore.dart';
import '../../domain/entities/done_chore.dart';
import 'chore_card.dart';
import 'chore_icon_tile.dart';
import 'chore_text.dart';
import 'points.dart';

/// What the neighbours want to hear from the user: a swap, points
/// for a chore, a vote, a chore to do again. Only with [ChoreBoard.hasAsks].
class Asks extends StatelessWidget {
  const Asks(
    this.board, {
    super.key,
    required this.onSwap,
    required this.onOffer,
    required this.onEntry,
  });

  final ChoreBoard board;
  final void Function(SwapAsk ask) onSwap;
  final void Function(Chore chore) onOffer;
  final void Function(DoneChore entry) onEntry;

  @override
  Widget build(BuildContext context) {
    final ChoreBoard(:swapAsks, :offers, :disputes, :redos) = board;
    final count =
        swapAsks.length + offers.length + disputes.length + redos.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        ChoreSectionTitle(
          LocaleKeys.fair_asks.tr(args: ['$count']),
          color: context.colors.textPrimary,
        ),
        for (final entry in redos)
          ChoreCard(
            title: entry.title,
            details: LocaleKeys.fair_redoAsk.tr(),
            look: ChoreCardLook.late,
            leading: ChoreIconTile(entry.icon),
            trailing: PointsBadge(entry.points, pending: true),
            onTap: () => onEntry(entry),
          ),
        for (final ask in swapAsks)
          ChoreCard(
            title: ask.chore.title,
            details:
                '${(ask.inReturn == null ? LocaleKeys.swap_favourAsk : LocaleKeys.swap_swapAsk).tr(args: [board.member(ask.swap.from)!.name])}'
                ' · ${ChoreText.near(ask.swap.dueAt.toLocal(), board.now)}',
            look: ChoreCardLook.mine,
            leading: _avatar(ask.swap.from),
            trailing: PointsBadge(ask.chore.shownPoints),
            onTap: () => onSwap(ask),
          ),
        for (final entry in disputes)
          ChoreCard(
            title: entry.title,
            details: LocaleKeys.fair_disputeAsk.tr(
              args: [
                board.member(entry.objection!.by)?.name ??
                    LocaleKeys.fair_offerGone.tr(),
                ChoreText.clock(entry.objection!.closesAt),
              ],
            ),
            look: ChoreCardLook.mine,
            leading: _avatar(entry.objection!.by),
            trailing: PointsBadge(entry.points),
            onTap: () => onEntry(entry),
          ),
        for (final chore in offers)
          ChoreCard(
            title: chore.title,
            details: ChoreText.offer(chore, board),
            look: ChoreCardLook.mine,
            leading: _avatar(chore.offer!.by),
            trailing: PointsBadge(chore.offer!.points),
            onTap: () => onOffer(chore),
          ),
      ],
    );
  }

  Widget? _avatar(String id) => switch (board.member(id)) {
    null => null,
    final member => PigAvatar(member.pig, size: 40),
  };
}
