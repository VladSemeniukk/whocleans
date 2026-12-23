import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/button_pair.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../chores/domain/chore_board.dart';
import '../../../chores/presentation/chore_action_cubit.dart';
import '../../../chores/presentation/widgets/chore_text.dart';
import '../../../chores/presentation/widgets/points.dart';

/// Figma `Моя черга`: the most urgent chore of the user.
class MyTurnCard extends StatelessWidget {
  const MyTurnCard(
    this.turn, {
    super.key,
    required this.board,
    required this.roomId,
    required this.onSwap,
  });

  final Turn turn;
  final ChoreBoard board;
  final String roomId;

  /// Asks somebody else to do it.
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final running = context.select<ChoreActionCubit, bool>(
      (cubit) => cubit.state.isRunning(turn.chore),
    );
    final details = AppTextStyles.label.copyWith(color: c.textOnAccent);
    final done = AppButton(
      label: LocaleKeys.chores_complete.tr(),
      busy: running,
      onTap: () {
        unawaited(HapticFeedback.mediumImpact());
        unawaited(
          context.read<ChoreActionCubit>().complete(
            roomId: roomId,
            chore: turn.chore,
            userId: board.myId,
          ),
        );
      },
    );
    return ComicCard(
      color: c.accentOrange,
      radius: 26,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          Text(
            (board.isOverdue(turn)
                    ? LocaleKeys.home_yourTurnLate
                    : turn.spun
                    ? LocaleKeys.home_wheelTurn
                    : LocaleKeys.home_yourTurn)
                .tr(),
            style: AppTextStyles.tab
                .weight(FontWeight.w800)
                .copyWith(color: c.textOnAccent, letterSpacing: 0.6),
          ),
          Text(
            turn.chore.title,
            style: AppTextStyles.title.copyWith(
              fontSize: 32,
              color: c.textOnAccent,
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PointsText('+${turn.chore.shownPoints}', style: details),
              Text(' · ${ChoreText.due(turn, board.now)}', style: details),
            ],
          ),
          if (ChoreText.swap(turn, board) case final note?)
            Text(
              ChoreText.capital(note),
              style: details.weight(FontWeight.w700),
            ),
          if (ChoreText.unpaid(turn.chore, board.now) case final note?)
            Text(note, style: details.weight(FontWeight.w700)),
          const SizedBox(height: 2),
          if (board.canSwap(turn))
            ButtonPair(
              done,
              AppButton(
                label: LocaleKeys.swap_short.tr(),
                kind: AppButtonKind.outlined,
                hug: true,
                onTap: running ? null : onSwap,
              ),
              equal: false,
            )
          else
            done,
        ],
      ),
    );
  }
}
