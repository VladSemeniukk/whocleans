import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/pressable.dart';
import '../../../gen/locale_keys.gen.dart';
import '../../chores/domain/chore_board.dart';
import '../../chores/domain/entities/chore.dart';
import '../../chores/domain/entities/done_chore.dart';
import '../../chores/presentation/edit/edit_chore_sheet.dart';
import '../../chores/presentation/save_chore_cubit.dart';
import '../../chores/presentation/swap/swap_cubit.dart';
import '../../chores/presentation/swap/swap_sheet.dart';
import '../../chores/presentation/widgets/asks.dart';
import '../../chores/presentation/widgets/board_builder.dart';
import '../../chores/presentation/widgets/chore_card.dart';
import '../../chores/presentation/widgets/chore_icon_tile.dart';
import '../../chores/presentation/widgets/chore_text.dart';
import '../../chores/presentation/widgets/points.dart';
import '../../chores/presentation/widgets/skeleton.dart';
import '../../chores/presentation/widgets/turn_card.dart';
import '../../room/domain/entities/room.dart';
import '../../room/presentation/widgets/invite_card.dart';
import '../../wheel/presentation/widgets/wheel_locked_card.dart';
import 'widgets/duty_week.dart';
import 'widgets/empty_day.dart';
import 'widgets/home_scene.dart';
import 'widgets/my_turn_card.dart';
import 'widgets/room_light.dart';

/// Figma `v2-04 Головна`, `v2-28 Головна · без сусідів` and `v2-42 Головна ·
/// завантаження`.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.myId,
    required this.onRoom,
    required this.onChores,
    required this.onAdd,
    required this.onCompleted,
    required this.onWheel,
    required this.onSwapAsk,
    required this.onOffer,
    required this.onEntry,
    required this.newSaveCubit,
    required this.newSwapCubit,
  });

  final String myId;
  final VoidCallback onRoom;
  final VoidCallback onChores;
  final VoidCallback onAdd;
  final void Function(Completion completion) onCompleted;
  final void Function(Chore chore) onWheel;
  final void Function(SwapAsk ask) onSwapAsk;
  final void Function(Chore chore) onOffer;
  final void Function(DoneChore entry) onEntry;

  /// One for each time the sheet of a chore opens.
  final SaveChoreCubit Function() newSaveCubit;
  final SwapCubit Function() newSwapCubit;

  @override
  Widget build(BuildContext context) => ChoreActionListener(
    onCompleted: onCompleted,
    child: BoardBuilder(
      myId: myId,
      fullPage: true,
      loading: const Scaffold(body: _Loading()),
      builder: _content,
    ),
  );

  Widget _content(BuildContext context, Room room, ChoreBoard board) {
    final c = context.colors;
    final alone = room.members.length == 1;
    final scene = RoomLight.at(board.now).colors(context);
    return Scaffold(
      backgroundColor: scene.wall,
      body: CustomScrollView(
        // No bounce: the colors above and below the content differ.
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: HomeScene(room: room, board: board, onRoom: onRoom),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: ColoredBox(
              color: scene.floor,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s16,
                  AppSpacing.screen,
                  // Clear of the floating tab bar.
                  AppSpacing.s16 + MediaQuery.paddingOf(context).bottom,
                ),
                decoration: BoxDecoration(
                  color: c.bgSurface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(36),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s16,
                  children: [
                    if (alone) InviteCard(room),
                    _chores(context, room, board, week: !alone),
                    if (alone) const WheelLockedCard(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// [week]: with who is on duty when. Alone there is nothing to compare.
  Widget _chores(
    BuildContext context,
    Room room,
    ChoreBoard board, {
    bool week = false,
  }) {
    final my = board.today
        .where((turn) => turn.member?.id == board.myId)
        .firstOrNull;
    final others = [
      for (final turn in board.today)
        if (turn != my) turn,
    ];
    void swap(Turn turn) => unawaited(
      showSwapSheet(
        context,
        turn: turn,
        board: board,
        roomId: room.id,
        newCubit: newSwapCubit,
      ),
    );
    // Without them the screen would be empty.
    final next = others.isEmpty ? board.next(2) : const <Turn>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (my != null) ...[
          MyTurnCard(my, board: board, roomId: room.id, onSwap: () => swap(my)),
          const SizedBox(height: 6),
        ],
        if (board.hasAsks) ...[
          Asks(board, onSwap: onSwapAsk, onOffer: onOffer, onEntry: onEntry),
          const SizedBox(height: 6),
        ],
        if (week) ...[
          Text(
            LocaleKeys.home_onDuty.tr(),
            style: AppTextStyles.heading.copyWith(fontSize: 20),
          ),
          DutyWeek(board),
          const SizedBox(height: 6),
        ],
        if (my == null || others.isNotEmpty)
          _Title(
            board.today.isEmpty
                ? LocaleKeys.home_today.tr()
                : LocaleKeys.home_roomChores.tr(
                    args: ['${board.today.length}'],
                  ),
            onAll: onChores,
          ),
        if (board.today.isEmpty) EmptyDay(board, onAdd: onAdd),
        for (final turn in others)
          TurnCard(
            turn,
            board: board,
            roomId: room.id,
            onWheel: onWheel,
            onSwap: swap,
            onEdit: (chore) => unawaited(
              showEditChoreSheet(
                context,
                chore: chore,
                board: board,
                roomId: room.id,
                newCubit: newSaveCubit,
              ),
            ),
          ),
        if (next.isNotEmpty) ...[
          if (board.today.isEmpty) const SizedBox(height: 2),
          _Title(
            LocaleKeys.home_next.tr(),
            onAll: board.today.isEmpty ? null : onChores,
          ),
          for (final turn in next)
            ChoreCard(
              title: turn.chore.title,
              details: [
                ChoreText.capital(ChoreText.day(turn.due, board.now)),
                ChoreText.who(turn, board.myId),
                ?ChoreText.swap(turn, board),
                ChoreText.due(turn, board.now),
              ].join(' · '),
              leading: ChoreIconTile(turn.chore.icon, size: 40),
              trailing: PointsText('+${turn.chore.shownPoints}'),
              onTap: board.canSwap(turn) ? () => swap(turn) : null,
            ),
        ],
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text, {required this.onAll});

  final String text;

  /// Opens all chores.
  final VoidCallback? onAll;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.s12,
    children: [
      Text(text, style: AppTextStyles.heading.copyWith(fontSize: 20)),
      if (onAll != null)
        Semantics(
          container: true,
          button: true,
          child: Pressable(
            onTap: onAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                LocaleKeys.home_allChores.tr(),
                style: AppTextStyles.label.copyWith(
                  color: context.colors.accentTertiary,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Skeleton(
    child: SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screen,
          vertical: AppSpacing.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 180, height: 34),
                SkeletonBox(width: 78, height: 34, radius: 17),
              ],
            ),
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: SkeletonBox(width: 110, height: 22, radius: 11),
            ),
            const SizedBox(height: 14),
            const Center(
              child: SkeletonBox(width: 170, height: 170, radius: 85),
            ),
            const SizedBox(height: 32),
            const SkeletonBox(height: 150, radius: 26),
            const SizedBox(height: 12),
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: SkeletonBox(width: 180, height: 22),
            ),
            Row(
              spacing: 6,
              children: [
                for (var i = 0; i < DateTime.daysPerWeek; i++)
                  const Expanded(child: SkeletonBox(height: 74, radius: 16)),
              ],
            ),
            const SizedBox(height: 10),
            const SkeletonBox(height: 60, radius: 18),
          ],
        ),
      ),
    ),
  );
}
