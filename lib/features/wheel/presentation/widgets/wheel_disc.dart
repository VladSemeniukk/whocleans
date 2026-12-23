import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../../room/domain/entities/room.dart';
import '../../domain/wheel_turn.dart';

/// The wheel from Figma `v2-03 Колесо`, turned by [angle]. The neighbours
/// stay upright while it turns.
class WheelDisc extends StatelessWidget {
  const WheelDisc({
    super.key,
    required this.members,
    required this.angle,
    required this.size,
  });

  final List<Member> members;
  final Animation<double> angle;

  /// Of the rim, 326 in Figma.
  final double size;

  /// Around the rim. One is under the pointer at the angle 0.
  static const pegs = 24;

  /// Of the sector [i] out of [count].
  static Color colorOf(AppColors c, int i, int count) {
    final colors = [
      c.accentSecondary,
      c.accentOrange,
      c.accentTertiary,
      c.accentHighlight,
    ];
    // The last sector is next to the first: they must differ too.
    return colors[i > 0 && i == count - 1 && i % 4 == 0 ? 1 : i % 4];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final unit = size / 326;
    final count = members.length;
    final sector = WheelTurn.sector(count);
    // From the middle of the wheel. Many neighbours sit closer to the rim.
    final radius = (count > 6 ? 108 : 97) * unit;
    final width = min(60 * unit, 2 * pi * radius / count * 0.66);

    Widget seat(int i) {
      final color = colorOf(c, i, count);
      return SizedBox(
        width: max(width, 2 * pi * radius / count * 0.9).clamp(0, 90 * unit),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Container(
              width: width,
              height: width,
              padding: EdgeInsets.all(3 * unit),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.bgSurface,
              ),
              child: PigAvatar(members[i].pig, size: width),
            ),
            Text(
              members[i].name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              // The names are a part of the picture.
              textScaler: TextScaler.noScaling,
              style: AppTextStyles.label.copyWith(
                fontSize: (count > 8 ? 9 : 12) * unit,
                color: color == c.accentHighlight
                    ? c.textPrimary
                    : c.textOnAccent,
              ),
            ),
          ],
        ),
      );
    }

    final seats = [for (var i = 0; i < count; i++) seat(i)];
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: c.accentOrange.withValues(alpha: 0.35),
                  blurRadius: 36,
                  spreadRadius: 15 * unit,
                ),
              ],
            ),
            child: SizedBox.square(dimension: size),
          ),
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: angle,
              child: CustomPaint(
                size: Size.square(size),
                painter: _DiscPainter(
                  sectors: [
                    for (var i = 0; i < count; i++) colorOf(c, i, count),
                  ],
                  rim: c.bgSurface,
                  peg: c.accentHighlight,
                  line: c.outline,
                ),
              ),
              builder: (context, disc) => Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(angle: angle.value, child: disc),
                  for (final (i, child) in seats.indexed)
                    Transform.translate(
                      offset: Offset.fromDirection(
                        angle.value + i * sector - pi / 2,
                        radius,
                      ),
                      child: child,
                    ),
                ],
              ),
            ),
          ),
          ThemedSvg(Assets.icons.wheel.hub, size: 56 * unit),
          Positioned(
            top: -18.5 * unit,
            child: ThemedSvg(
              Assets.icons.wheel.pointer,
              size: 31 * unit,
              height: 50 * unit,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscPainter extends CustomPainter {
  const _DiscPainter({
    required this.sectors,
    required this.rim,
    required this.peg,
    required this.line,
  });

  final List<Color> sectors;
  final Color rim;
  final Color peg;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 326;
    final center = size.center(Offset.zero);
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * unit;

    canvas
      ..drawCircle(center, 163 * unit, Paint()..color = rim)
      ..drawCircle(center, 164 * unit, stroke(line.withValues(alpha: 0.12), 2));
    final sweep = WheelTurn.sector(sectors.length);
    final disc = Rect.fromCircle(center: center, radius: 148 * unit);
    for (final (i, color) in sectors.indexed) {
      final start = (i - 0.5) * sweep - pi / 2;
      canvas
        ..drawArc(disc, start, sweep, true, Paint()..color = color)
        ..drawArc(disc, start, sweep, true, stroke(rim, 6));
    }
    for (var i = 0; i < WheelDisc.pegs; i++) {
      final at =
          center +
          Offset.fromDirection(i * 2 * pi / WheelDisc.pegs, 156 * unit);
      canvas
        ..drawCircle(at, 4.5 * unit, Paint()..color = peg)
        ..drawCircle(at, 5 * unit, stroke(line.withValues(alpha: 0.25), 1));
    }
  }

  @override
  bool shouldRepaint(_DiscPainter old) =>
      !listEquals(old.sectors, sectors) ||
      old.rim != rim ||
      old.peg != peg ||
      old.line != line;
}
