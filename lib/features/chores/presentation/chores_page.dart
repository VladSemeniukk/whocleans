import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/pressable.dart';
import '../../../core/ui/widgets/segments.dart';
import '../../../gen/locale_keys.gen.dart';
import '../domain/chore_board.dart';
import '../domain/entities/chore.dart';
import '../domain/entities/done_chore.dart';
import 'edit/edit_chore_sheet.dart';
import 'save_chore_cubit.dart';
import 'swap/swap_cubit.dart';
import 'swap/swap_sheet.dart';
import 'tabs/all_tab.dart';
import 'tabs/today_tab.dart';
import 'tabs/week_tab.dart';
import 'widgets/board_builder.dart';
import 'widgets/skeleton.dart';

enum _Tab { today, week, all }

/// The chores tab: Figma `v2-08`, `v2-27`, `v2-54`, `v2-58`.
class ChoresPage extends StatefulWidget {
  const ChoresPage({
    super.key,
    required this.myId,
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
  State<ChoresPage> createState() => _ChoresPageState();
}

class _ChoresPageState extends State<ChoresPage> {
  var _tab = _Tab.today;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChoreActionListener(
        onCompleted: widget.onCompleted,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screen,
            // The list goes on under the status bar.
            AppSpacing.s8 + MediaQuery.paddingOf(context).top,
            AppSpacing.screen,
            // Clear of the floating tab bar.
            AppSpacing.s16 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s12,
              runSpacing: AppSpacing.s8,
              children: [
                Text(
                  LocaleKeys.chores_title.tr(),
                  style: AppTextStyles.display.copyWith(fontSize: 38),
                ),
                _AddButton(onTap: widget.onAdd),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            Segments(
              strong: true,
              options: {
                _Tab.today: LocaleKeys.chores_today.tr(),
                _Tab.week: LocaleKeys.chores_week.tr(),
                _Tab.all: LocaleKeys.chores_all.tr(),
              },
              selected: _tab,
              onSelect: (tab) => setState(() => _tab = tab),
            ),
            const SizedBox(height: AppSpacing.s12),
            BoardBuilder(
              myId: widget.myId,
              loading: const _Loading(),
              builder: (context, room, board) {
                void swap(Turn turn) => unawaited(
                  showSwapSheet(
                    context,
                    turn: turn,
                    board: board,
                    roomId: room.id,
                    newCubit: widget.newSwapCubit,
                  ),
                );
                return switch (_tab) {
                  _Tab.today => TodayTab(
                    board: board,
                    roomId: room.id,
                    onAdd: widget.onAdd,
                    onWheel: widget.onWheel,
                    onSwap: swap,
                    onSwapAsk: widget.onSwapAsk,
                    onOffer: widget.onOffer,
                    onEntry: widget.onEntry,
                    onEdit: (chore) => unawaited(
                      showEditChoreSheet(
                        context,
                        chore: chore,
                        board: board,
                        roomId: room.id,
                        newCubit: widget.newSaveCubit,
                      ),
                    ),
                  ),
                  _Tab.week => WeekTab(board: board, onSwap: swap),
                  _Tab.all => AllTab(
                    board: board,
                    roomId: room.id,
                    newSaveCubit: widget.newSaveCubit,
                  ),
                };
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = AppTextStyles.button.copyWith(color: c.textOnAccent);
    return Semantics(
      container: true,
      button: true,
      label: LocaleKeys.choreForm_title.tr(),
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: c.accentOrange,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: c.accentOrange.withValues(alpha: 0.35),
                offset: const Offset(0, 6),
                blurRadius: 14,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Text('+', style: style.copyWith(fontSize: 22)),
              Flexible(child: Text(LocaleKeys.chores_add.tr(), style: style)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Skeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        SkeletonBox(width: 110, height: 16),
        SkeletonBox(height: 62, radius: 20),
        SkeletonBox(height: 62, radius: 20),
        SkeletonBox(width: 140, height: 16),
        SkeletonBox(height: 62, radius: 20),
      ],
    ),
  );
}
