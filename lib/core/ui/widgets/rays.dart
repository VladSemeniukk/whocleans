import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The comic rays behind a big moment, from one point at [center] of the
/// height.
class RaysPainter extends CustomPainter {
  const RaysPainter({
    required this.background,
    required this.ray,
    this.center = defaultCenter,
  });

  final Color background;
  final Color ray;
  final double center;

  static const defaultCenter = 0.36;
  static const _count = 16;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      // The rays are longer than the page: without this they stay on the
      // neighbour page when this one slides away.
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = background);
    final middle = Offset(size.width / 2, size.height * center);
    final radius = size.longestSide * 1.2;
    const step = 2 * pi / _count;
    for (var i = 0; i < _count; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(middle.dx, middle.dy)
          ..lineTo(
            middle.dx + radius * cos(i * step),
            middle.dy + radius * sin(i * step),
          )
          ..lineTo(
            middle.dx + radius * cos((i + 0.5) * step),
            middle.dy + radius * sin((i + 0.5) * step),
          )
          ..close(),
        Paint()..color = ray,
      );
    }
  }

  @override
  bool shouldRepaint(RaysPainter old) =>
      old.background != background || old.ray != ray || old.center != center;
}
