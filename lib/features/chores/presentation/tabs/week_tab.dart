import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/chore_board.dart';
import '../widgets/chore_card.dart';
import '../widgets/chore_icon_tile.dart';
import '../widgets/chore_text.dart';
import '../widgets/points.dart';

/// Figma `v2-58 Справи · Тиждень`: today and six days ahead.
class WeekTab extends StatelessWidget {
  const WeekTab({super.key, required this.board, required this.onSwap});

  final ChoreBoard board;
  final void Function(Turn turn) onSwap;

  bool _isMine(Turn turn) => turn.member?.id == board.myId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final days = [
      for (var i = 1; i < DateTime.daysPerWeek; i++)
        if (board.ahead(i).isNotEmpty) i,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Row(
            spacing: 6,
            children: [
              for (var i = 0; i < DateTime.daysPerWeek; i++)
                Expanded(
                  child: _Day(
                    board.day(i),
                    today: i == 0,
                    mine: (i == 0 ? board.today : board.ahead(i))
                        .where(_isMine)
                        .length,
                  ),
                ),
            ],
          ),
        ),
        Text(
          [
            LocaleKeys.chores_dotsHint.tr(),
            if (days.expand(board.ahead).any(board.canSwap))
              LocaleKeys.swap_weekHint.tr(),
          ].join('\n'),
          style: AppTextStyles.caption.copyWith(
            fontSize: 11,
            color: c.textSecondary,
          ),
        ),
        if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s32),
            child: Text(
              LocaleKeys.chores_weekEmpty.tr(),
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: c.textSecondary),
            ),
          ),
        for (final day in days) ...[
          ChoreSectionTitle(_title(day)),
          for (final turn in board.ahead(day))
            ChoreCard(
              title: turn.chore.title,
              details: [
                ChoreText.who(turn, board.myId),
                ?ChoreText.swap(turn, board),
                ChoreText.due(turn, board.now),
              ].join(' · '),
              look: _isMine(turn) ? ChoreCardLook.mine : ChoreCardLook.plain,
              leading: ChoreIconTile(turn.chore.icon, size: 32),
              trailing: PointsText('+${turn.chore.shownPoints}'),
              onTap: board.canSwap(turn) ? () => onSwap(turn) : null,
            ),
        ],
      ],
    );
  }

  /// «ЗАВТРА · ЧТ 4», «ПТ 5».
  String _title(int days) {
    final day = board.day(days);
    final name = '${ChoreText.weekday(day.weekday).toUpperCase()} ${day.day}';
    return days == 1 ? '${LocaleKeys.chores_tomorrow.tr()} · $name' : name;
  }
}

class _Day extends StatelessWidget {
  const _Day(this.day, {required this.today, required this.mine});

  final DateTime day;
  final bool today;

  /// How many chores of the user it has.
  final int mine;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: today ? c.bgInverse : c.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.outline, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            ChoreText.weekday(day.weekday),
            style: AppTextStyles.tab.copyWith(
              color: today ? c.textOnAccent : c.textSecondary,
            ),
          ),
          Text(
            '${day.day}',
            style: AppTextStyles.title.copyWith(
              fontSize: 20,
              height: 1,
              color: today ? c.textOnAccent : c.textPrimary,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 2,
            children: [
              // The height stays without the dots too.
              const SizedBox(height: 5),
              for (var i = 0; i < mine.clamp(0, 4); i++)
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.accentOrange,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
