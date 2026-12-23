import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/pig_scene.dart';
import '../../../core/ui/widgets/pressable.dart';
import '../../../gen/assets.gen.dart';
import '../../../gen/locale_keys.gen.dart';
import '../../chores/domain/chore_board.dart';
import '../../chores/domain/entities/chore.dart';
import '../../chores/presentation/edit/edit_chore_sheet.dart';
import '../../chores/presentation/save_chore_cubit.dart';
import '../../chores/presentation/widgets/board_builder.dart';
import '../../chores/presentation/widgets/skeleton.dart';
import '../../chores/presentation/widgets/turn_card.dart';
import '../../room/domain/entities/room.dart';
import '../../room/presentation/widgets/invite_card.dart';
import '../../wheel/presentation/widgets/wheel_locked_card.dart';
import 'widgets/duty_week.dart';
import 'widgets/home_scene.dart';
import 'widgets/my_turn_card.dart';
import 'widgets/roommates.dart';

/// Figma `v2-04 Головна`, `v2-28 Головна · без сусідів` and `v2-42 Головна ·
/// завантаження`.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.myId,
    required this.onRoom,
    required this.onChores,
    required this.onCompleted,
    required this.onWheel,
    required this.newSaveCubit,
  });

  final String myId;
  final VoidCallback onRoom;
  final VoidCallback onChores;
  final void Function(int points) onCompleted;
  final void Function(Chore chore) onWheel;

  /// One for each time the sheet of a chore opens.
  final SaveChoreCubit Function() newSaveCubit;

  @override
  Widget build(BuildContext context) => ChoreActionListener(
    onCompleted: onCompleted,
    child: BoardBuilder(
      myId: myId,
      loading: const Scaffold(body: _Loading()),
      builder: (context, room, board) => room.members.length == 1
          ? _alone(context, room, board)
          : _together(context, room, board),
    ),
  );

  Widget _together(BuildContext context, Room room, ChoreBoard board) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.accentSecondarySoft,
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
              color: c.sceneFloor,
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
                child: _chores(context, room, board, week: true),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _alone(BuildContext context, Room room, ChoreBoard board) {
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s16,
            AppSpacing.screen,
            AppSpacing.s16 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Row(
              spacing: AppSpacing.s12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.s4,
                    children: [
                      Text(
                        room.name,
                        style: AppTextStyles.display.copyWith(fontSize: 38),
                      ),
                      Text(
                        LocaleKeys.home_aloneDetails.tr(),
                        style: AppTextStyles.body
                            .weight(FontWeight.w600)
                            .copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                Roommates(room.members, onTap: onRoom),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            PigScene(
              pig: Assets.images.pigs.hero,
              text: LocaleKeys.home_alone.tr(),
              blob: c.accentSecondary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: AppSpacing.s16),
            InviteCard(room),
            const SizedBox(height: AppSpacing.s20),
            _chores(context, room, board),
            const SizedBox(height: AppSpacing.s16),
            const WheelLockedCard(),
          ],
        ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (my != null) ...[
          MyTurnCard(my, board: board, roomId: room.id),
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
        _RoomChoresTitle(board.today.length, onAll: onChores),
        for (final turn in board.today)
          if (turn != my)
            TurnCard(
              turn,
              board: board,
              roomId: room.id,
              onWheel: onWheel,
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
      ],
    );
  }
}

class _RoomChoresTitle extends StatelessWidget {
  const _RoomChoresTitle(this.count, {required this.onAll});

  final int count;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.s12,
    children: [
      Text(
        LocaleKeys.home_roomChores.tr(args: ['$count']),
        style: AppTextStyles.heading.copyWith(fontSize: 20),
      ),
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
