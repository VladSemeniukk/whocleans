import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The small wheel in a dark circle, from the wheel button of Figma.
class WheelIcon extends StatelessWidget {
  const WheelIcon({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 14 / 66),
      decoration: BoxDecoration(shape: BoxShape.circle, color: c.bgInverse),
      child: CustomPaint(
        painter: _WheelPainter(
          // Clockwise from the right, as in Figma.
          segments: [
            c.accentSecondary,
            c.accentOrange,
            c.accentTertiary,
            c.accentHighlight,
          ],
          hub: c.bgSurface,
        ),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter({required this.segments, required this.hub});

  final List<Color> segments;
  final Color hub;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final sweep = 2 * math.pi / segments.length;
    for (final (i, color) in segments.indexed) {
      canvas.drawArc(rect, i * sweep, sweep, true, Paint()..color = color);
    }
    canvas.drawCircle(rect.center, size.width * 5 / 38, Paint()..color = hub);
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.hub != hub || !listEquals(old.segments, segments);
}
