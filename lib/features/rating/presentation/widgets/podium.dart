import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/speech_bubble.dart';
import '../../../../gen/assets.gen.dart';
import '../../../chores/presentation/widgets/points.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../domain/rating.dart';
import 'dashed_box.dart';

/// The first three. A place nobody has taken is dashed.
class Podium extends StatelessWidget {
  const Podium(this.scores, {super.key, this.bubble});

  /// The first is the winner. More than three are left out.
  final List<Score> scores;

  /// What the pig says from the first place while everything is at zero.
  final String? bubble;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget place(int place, double height, Color color) => Expanded(
      child: scores.length >= place
          ? _Taken(
              scores[place - 1],
              place: place,
              height: height,
              color: color,
            )
          : _Free(
              place: place,
              height: height,
              color: color,
              pig: place == 1 && bubble != null,
              levelled: scores.isNotEmpty,
            ),
    );
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: scores.isEmpty ? 24 : 0,
      children: [
        place(2, 120, c.accentTertiary),
        place(1, 170, c.accentOrange),
        place(3, 90, c.accentSecondary),
      ],
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (bubble case final bubble?)
            Align(
              alignment: const Alignment(0.95, 0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 170),
                child: SpeechBubble(bubble),
              ),
            ),
          row,
        ],
      ),
    );
  }
}

class _Taken extends StatelessWidget {
  const _Taken(
    this.score, {
    required this.place,
    required this.height,
    required this.color,
  });

  final Score score;
  final int place;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final first = place == 1;
    return Column(
      children: [
        if (first)
          CustomPaint(
            size: const Size(54, 28),
            painter: _CrownPainter(fill: c.accentHighlight, line: c.outline),
          ),
        PigAvatar(score.member.pig, size: first ? 78 : 66),
        const SizedBox(height: AppSpacing.s4),
        Text(
          score.member.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyStrong,
        ),
        const SizedBox(height: AppSpacing.s4),
        Container(
          height: height,
          alignment: const Alignment(0, -0.5),
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: c.outline, width: 4),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Text(
            '$place',
            style: AppTextStyles.hero.copyWith(
              fontSize: first ? 60 : 44,
              height: 1,
              color: c.textOnAccent,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        _Points(score.points),
      ],
    );
  }
}

class _Points extends StatelessWidget {
  const _Points(this.points);

  final int points;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: c.outline, width: 2),
      ),
      child: PointsText('$points'),
    );
  }
}

class _Free extends StatelessWidget {
  const _Free({
    required this.place,
    required this.height,
    required this.color,
    required this.pig,
    required this.levelled,
  });

  final int place;
  final double height;
  final Color color;
  final bool pig;

  /// Keeps the room for the points of those next to it.
  final bool levelled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        if (pig)
          // Stands on the edge.
          Transform.translate(
            offset: const Offset(0, 6),
            child: Assets.images.pigs.hero.svg(
              height: 118,
              excludeFromSemantics: true,
            ),
          )
        else ...[
          DashedBox(
            line: c.textSecondary,
            fill: c.bgSurface,
            radius: const BorderRadius.all(Radius.circular(26)),
            child: SizedBox.square(
              dimension: 52,
              child: Center(
                child: Text(
                  '?',
                  style: AppTextStyles.heading.copyWith(color: c.textSecondary),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
        DashedBox(
          line: color,
          fill: color.withValues(alpha: 0.16),
          radius: const BorderRadius.vertical(top: Radius.circular(18)),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Center(
              child: Text(
                '$place',
                style: AppTextStyles.hero.copyWith(
                  fontSize: 46,
                  height: 1,
                  color: color,
                ),
              ),
            ),
          ),
        ),
        if (levelled) ...[
          const SizedBox(height: AppSpacing.s8),
          const Visibility.maintain(visible: false, child: _Points(0)),
        ],
      ],
    );
  }
}

class _CrownPainter extends CustomPainter {
  const _CrownPainter({required this.fill, required this.line});

  final Color fill;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    final crown = Path()
      ..moveTo(w * 0.06, h)
      ..lineTo(w * 0.02, h * 0.2)
      ..lineTo(w * 0.28, h * 0.55)
      ..lineTo(w * 0.5, h * 0.06)
      ..lineTo(w * 0.72, h * 0.55)
      ..lineTo(w * 0.98, h * 0.2)
      ..lineTo(w * 0.94, h)
      ..close();
    canvas
      ..drawPath(crown, Paint()..color = fill)
      ..drawPath(
        crown,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_CrownPainter old) => old.fill != fill || old.line != line;
}
