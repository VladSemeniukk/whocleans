import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../core/ui/widgets/pig_scene.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/done_chore.dart';
import '../widgets/board_builder.dart';
import '../widgets/chore_text.dart';
import '../widgets/points.dart';
import '../widgets/waiting_card.dart';
import 'object_sheet.dart';
import 'review_cubit.dart';
import 'review_page.dart';

/// Figma `v2-25 Деталі справи`, without the photo and the fine: a chore that
/// was done, and what the room thinks of it.
class EntryPage extends StatelessWidget {
  const EntryPage({
    super.key,
    required this.entry,
    required this.myId,
    required this.onClose,
  });

  /// As it was when the page opened; the page follows the changes.
  final DoneChore entry;
  final String myId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BoardBuilder(
      myId: myId,
      fullPage: true,
      onBack: onClose,
      loading: const Center(child: CircularProgressIndicator()),
      builder: (context, room, board) => _content(
        context,
        room.id,
        board,
        board.done.where((it) => it.id == entry.id).firstOrNull ?? entry,
      ),
    ),
  );

  Widget _content(
    BuildContext context,
    String roomId,
    ChoreBoard board,
    DoneChore entry,
  ) {
    final status = board.statusOf(entry);
    final mine = entry.by == myId;
    return ReviewPage(
      title: entry.title,
      badge: PointsBadge(
        entry.points,
        done: status == DoneStatus.counted,
        pending: status == DoneStatus.rejected,
      ),
      onClose: onClose,
      actions: _actions(context, roomId, entry, status),
      children: [
        _Performer(entry, board: board),
        if (entry.objection case final objection?)
          _ObjectionCard(objection, name: _name(board, objection.by)),
        ...switch (status) {
          DoneStatus.waiting => [WaitingCard(countsAt: entry.countsAt)],
          DoneStatus.disputed => [
            _VotesCard(entry.objection!, board: board),
            ReviewNote(LocaleKeys.fair_rules.tr()),
            if (entry.objection!.votes[myId] case final vote?)
              ReviewNote(
                LocaleKeys.fair_myVote.tr(args: [_voteText(vote).tr()]),
              ),
            PigScene(
              pig: Assets.images.pigs.grumpy,
              text: LocaleKeys.fair_voteBubble.tr(),
              size: 90,
            ),
          ],
          DoneStatus.rejected => [
            ReviewNote(
              (mine
                      ? LocaleKeys.fair_redoDetailsMine
                      : LocaleKeys.fair_redoDetails)
                  .tr(),
            ),
          ],
          DoneStatus.counted => [
            ReviewNote(
              entry.points == 0
                  ? ChoreText.capital(LocaleKeys.fair_noPoints.tr())
                  : LocaleKeys.fair_countedDetails.tr(),
            ),
          ],
        },
      ],
    );
  }

  static String _name(ChoreBoard board, String id) =>
      board.member(id)?.name ?? LocaleKeys.fair_offerGone.tr();

  static String _voteText(bool counts) =>
      counts ? LocaleKeys.fair_count : LocaleKeys.fair_redo;

  List<Widget> _actions(
    BuildContext context,
    String roomId,
    DoneChore entry,
    DoneStatus status,
  ) {
    final cubit = context.read<ReviewCubit>();
    final busy = context.watch<ReviewCubit>().state.busy;
    final mine = entry.by == myId;
    final vote = entry.objection?.votes[myId];

    Widget button(
      String label,
      AppButtonKind kind,
      Future<void> Function() on,
    ) => AppButton(
      label: label.tr(),
      kind: kind,
      onTap: busy ? null : () => unawaited(on()),
    );
    Widget voteButton(
      String label,
      AppButtonKind kind, {
      required bool counts,
    }) => button(
      label,
      kind,
      () => cubit.vote(
        roomId: roomId,
        entry: entry,
        userId: myId,
        counts: counts,
      ),
    );
    Widget redone(AppButtonKind kind) => button(
      LocaleKeys.fair_redone,
      kind,
      () => cubit.redo(roomId: roomId, entry: entry),
    );

    return switch (status) {
      DoneStatus.waiting when !mine => [
        button(LocaleKeys.fair_object, AppButtonKind.dangerSoft, () async {
          final text = await showObjectSheet(context);
          if (text == null) return;
          await cubit.object(
            roomId: roomId,
            entry: entry,
            userId: myId,
            text: text,
          );
        }),
      ],
      DoneStatus.disputed when mine => [
        redone(AppButtonKind.outlined),
        if (vote == null)
          voteButton(
            LocaleKeys.fair_countMine,
            AppButtonKind.dark,
            counts: true,
          ),
      ],
      DoneStatus.disputed => [
        if (vote != false)
          voteButton(
            LocaleKeys.fair_redo,
            AppButtonKind.dangerSoft,
            counts: false,
          ),
        if (vote != true)
          voteButton(LocaleKeys.fair_count, AppButtonKind.dark, counts: true),
      ],
      DoneStatus.rejected when mine => [redone(AppButtonKind.dark)],
      _ => const [],
    };
  }
}

class _Performer extends StatelessWidget {
  const _Performer(this.entry, {required this.board});

  final DoneChore entry;
  final ChoreBoard board;

  @override
  Widget build(BuildContext context) {
    final member = board.member(entry.by);
    return Row(
      spacing: AppSpacing.s12,
      children: [
        if (member != null) PigAvatar(member.pig),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.fair_did.tr(
                  args: [EntryPage._name(board, entry.by)],
                ),
                style: AppTextStyles.bodyStrong,
              ),
              Text(
                LocaleKeys.fair_at.tr(
                  args: [
                    ChoreText.capital(ChoreText.ago(entry.at, board.now)),
                    ChoreText.clock(entry.at),
                  ],
                ),
                style: AppTextStyles.caption.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ObjectionCard extends StatelessWidget {
  const _ObjectionCard(this.objection, {required this.name});

  final Objection objection;
  final String name;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.bgHighlight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.accentOrange, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s4,
        children: [
          Text(
            LocaleKeys.fair_objects.tr(args: [name]),
            style: AppTextStyles.bodyStrong,
          ),
          if (objection.text.isNotEmpty)
            Text('«${objection.text}»', style: AppTextStyles.body),
        ],
      ),
    );
  }
}

class _VotesCard extends StatelessWidget {
  const _VotesCard(this.objection, {required this.board});

  final Objection objection;
  final ChoreBoard board;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Who has left has no voice.
    int count({required bool counts}) => board.members
        .where((member) => objection.votes[member.id] == counts)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.s12,
          children: [
            Text(LocaleKeys.fair_question.tr(), style: AppTextStyles.heading),
            Text(
              LocaleKeys.fair_until.tr(
                args: [ChoreText.clock(objection.closesAt)],
              ),
              style: AppTextStyles.label.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        ComicCard(
          radius: 20,
          child: Column(
            spacing: AppSpacing.s12,
            children: [
              _VoteRow(
                LocaleKeys.fair_count.tr(),
                count(counts: true),
                of: board.members.length,
                color: c.accentSecondary,
              ),
              _VoteRow(
                LocaleKeys.fair_redo.tr(),
                count(counts: false),
                of: board.members.length,
                color: c.statusOverdue,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VoteRow extends StatelessWidget {
  const _VoteRow(
    this.text,
    this.count, {
    required this.of,
    required this.color,
  });

  final String text;
  final int count;
  final int of;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: LocaleKeys.fair_votes.tr(args: [text, '$count']),
    excludeSemantics: true,
    child: Row(
      spacing: AppSpacing.s12,
      children: [
        Expanded(child: Text(text, style: AppTextStyles.label)),
        SizedBox(
          width: 90,
          child: LinearProgressIndicator(
            value: count / of,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: color,
            backgroundColor: context.colors.bgMuted,
          ),
        ),
        // As wide as the other row: the bars start at the same place.
        Text(
          '$count',
          style: AppTextStyles.bodyStrong.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}
