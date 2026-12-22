import 'package:material_ui/material_ui.dart';

/// A box with a dashed outline: a place that is still free.
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.line,
    required this.fill,
    required this.radius,
    required this.child,
  });

  final Color line;
  final Color fill;
  final BorderRadius radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedPainter(line: line, fill: fill, radius: radius),
    child: child,
  );
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter({
    required this.line,
    required this.fill,
    required this.radius,
  });

  final Color line;
  final Color fill;
  final BorderRadius radius;

  static const _dash = 6.0;
  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Path()
      ..addRRect(radius.toRRect((Offset.zero & size).deflate(1)));
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(box, Paint()..color = fill);
    for (final metric in box.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        canvas.drawPath(metric.extractPath(at, at + _dash), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) =>
      old.line != line || old.fill != fill || old.radius != radius;
}
