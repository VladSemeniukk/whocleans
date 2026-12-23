import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The comic rays behind a big moment, from one point at [center] of the
/// height.
class RaysPainter extends CustomPainter {
  const RaysPainter({
    required this.background,
    required this.ray,
    this.center = defaultCenter,
    this.count = 16,
    this.turn,
  }) : super(repaint: turn);

  final Color background;
  final Color ray;
  final double center;
  final int count;

  /// Turns them, one round from 0 to 1.
  final Animation<double>? turn;

  static const defaultCenter = 0.36;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      // The rays are longer than the page: without this they stay on the
      // neighbour page when this one slides away.
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = background);
    final middle = Offset(size.width / 2, size.height * center);
    final radius = size.longestSide * 1.2;
    final step = 2 * pi / count;
    final start = 2 * pi * (turn?.value ?? 0);
    for (var i = 0; i < count; i++) {
      final from = start + i * step;
      final to = from + step / 2;
      canvas.drawPath(
        Path()
          ..moveTo(middle.dx, middle.dy)
          ..lineTo(
            middle.dx + radius * cos(from),
            middle.dy + radius * sin(from),
          )
          ..lineTo(middle.dx + radius * cos(to), middle.dy + radius * sin(to))
          ..close(),
        Paint()..color = ray,
      );
    }
  }

  @override
  bool shouldRepaint(RaysPainter old) =>
      old.background != background ||
      old.ray != ray ||
      old.center != center ||
      old.count != count ||
      old.turn != turn;
}
