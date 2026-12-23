import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/app_colors.dart';
import '../../../core/ui/theme/app_dimens.dart';
import '../../../core/ui/theme/app_text_styles.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/comic_card.dart';
import '../../../gen/locale_keys.gen.dart';
import '../../chores/domain/chore_board.dart';
import '../../chores/presentation/widgets/board_builder.dart';
import '../../chores/presentation/widgets/points.dart';
import '../../chores/presentation/widgets/skeleton.dart';
import '../../profile/presentation/widgets/pig_avatar.dart';
import '../domain/rating.dart';
import 'widgets/podium.dart';

/// Figma `v2-09 Рейтинг` and `v2-29 Рейтинг · новий тиждень`, with the points
/// in place of the titles.
class RatingPage extends StatelessWidget {
  const RatingPage({super.key, required this.myId, required this.onChores});

  final String myId;
  final VoidCallback onChores;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        // The list goes on under the status bar.
        AppSpacing.s32 + MediaQuery.paddingOf(context).top,
        AppSpacing.screen,
        // Clear of the floating tab bar.
        AppSpacing.s16 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(
          LocaleKeys.rating_champions.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.hero,
        ),
        const SizedBox(height: AppSpacing.s12),
        BoardBuilder(
          myId: myId,
          loading: const _Loading(),
          builder: (context, _, board) => _week(context, board),
        ),
      ],
    ),
  );

  Widget _week(BuildContext context, ChoreBoard board) {
    final scores = ratingOf(board.members, board.done, board.now);
    final fresh = scores.first.points == 0;
    final daysLeft = DateTime.daysPerWeek + 1 - board.now.weekday;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          fresh
              ? LocaleKeys.rating_fresh.tr()
              : LocaleKeys.rating_daysLeft.plural(daysLeft),
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            fontSize: 13,
            color: context.colors.textSecondary,
          ),
        ),
        if (board.waitingPoints > 0) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            LocaleKeys.fair_ratingWaiting.tr(args: ['${board.waitingPoints}']),
            textAlign: TextAlign.center,
            style: AppTextStyles.label.copyWith(
              color: context.colors.accentTertiary,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s32),
        if (fresh) ...[
          Podium(const [], bubble: LocaleKeys.rating_freshBubble.tr()),
          const SizedBox(height: AppSpacing.s32),
          AppButton(label: LocaleKeys.rating_toChores.tr(), onTap: onChores),
        ] else ...[
          Podium(scores),
          const SizedBox(height: AppSpacing.s24),
          for (final (i, score) in scores.indexed.skip(3)) ...[
            _ScoreRow(place: i + 1, score: score),
            const SizedBox(height: AppSpacing.s12),
          ],
        ],
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.place, required this.score});

  final int place;
  final Score score;

  @override
  Widget build(BuildContext context) => ComicCard(
    radius: 22,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Row(
      spacing: AppSpacing.s12,
      children: [
        Text(
          '$place',
          style: AppTextStyles.heading.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        PigAvatar(score.member.pig, size: 46),
        Expanded(
          child: Text(score.member.name, style: AppTextStyles.bodyStrong),
        ),
        PointsText('${score.points}', style: AppTextStyles.bodyStrong),
      ],
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Skeleton(
    child: Column(
      spacing: AppSpacing.s24,
      children: [
        SkeletonBox(width: 220, height: 18),
        SizedBox(height: 60),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 4,
          children: [
            Expanded(child: SkeletonBox(height: 120, radius: 24)),
            Expanded(child: SkeletonBox(height: 170, radius: 24)),
            Expanded(child: SkeletonBox(height: 90, radius: 24)),
          ],
        ),
        SkeletonBox(height: 66, radius: 22),
      ],
    ),
  );
}
