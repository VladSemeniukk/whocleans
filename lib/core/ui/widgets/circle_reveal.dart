import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Shows [child] in a circle that grows from [center] until it covers all.
class CircleReveal extends StatelessWidget {
  const CircleReveal({
    super.key,
    required this.animation,
    required this.center,
    required this.edge,
    required this.child,
  });

  final Animation<double> animation;
  final Offset center;

  /// The line around the circle.
  final Color edge;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _Edge(animation, center, edge),
    child: ClipPath(clipper: _Circle(animation, center), child: child),
  );

  /// Reaches the farthest corner at 1.
  static double _radius(double t, Offset center, Size size) =>
      t *
      Offset(
        max(center.dx, size.width - center.dx),
        max(center.dy, size.height - center.dy),
      ).distance;
}

class _Circle extends CustomClipper<Path> {
  const _Circle(this.animation, this.center) : super(reclip: animation);

  final Animation<double> animation;
  final Offset center;

  @override
  Path getClip(Size size) => animation.value == 1
      ? (Path()..addRect(Offset.zero & size))
      : (Path()..addOval(
          Rect.fromCircle(
            center: center,
            radius: CircleReveal._radius(animation.value, center, size),
          ),
        ));

  @override
  bool shouldReclip(_Circle old) =>
      old.animation != animation || old.center != center;
}

class _Edge extends CustomPainter {
  const _Edge(this.animation, this.center, this.color)
    : super(repaint: animation);

  final Animation<double> animation;
  final Offset center;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (animation.value == 0 || animation.value == 1) return;
    canvas.drawCircle(
      center,
      CircleReveal._radius(animation.value, center, size),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_Edge old) =>
      old.animation != animation || old.center != center || old.color != color;
}
