import 'package:material_ui/material_ui.dart';

/// One piece of paper confetti, for a [Stack].
class Confetti extends StatelessWidget {
  const Confetti({
    super.key,
    required this.left,
    required this.top,
    required this.angle,
    required this.color,
  });

  final double left;
  final double top;
  final double angle;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
    left: left,
    top: top,
    child: Transform.rotate(
      angle: angle,
      child: Container(
        width: 18,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    ),
  );
}
