import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum BubbleTail { left, center, none }

/// Figma `Бульбашка Грязнюльки`: what the pig says. The tail at the bottom
/// points at it.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble(
    this.text, {
    super.key,
    this.fontSize = 16,
    this.tail = BubbleTail.left,
  });

  final String text;
  final double fontSize;
  final BubbleTail tail;

  static const _tailHeight = 14.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      painter: _BubblePainter(fill: c.bgSurface, line: c.outline, tail: tail),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10 + _tailHeight),
        child: Text(
          text,
          style: AppTextStyles.heading.copyWith(
            fontSize: fontSize,
            color: c.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter({
    required this.fill,
    required this.line,
    required this.tail,
  });

  final Color fill;
  final Color line;
  final BubbleTail tail;

  @override
  void paint(Canvas canvas, Size size) {
    final hasTail = tail != BubbleTail.none;
    final bottom = size.height - SpeechBubble._tailHeight;
    final left = tail == BubbleTail.center ? size.width / 2 - 12 : 20.0;
    final bubble = Path.combine(
      PathOperation.union,
      Path()..addRRect(
        RRect.fromLTRBR(
          1,
          1,
          size.width - 1,
          bottom,
          const Radius.circular(16),
        ),
      ),
      hasTail
          ? (Path()
              ..moveTo(left, bottom - 2)
              ..lineTo(left + 4, size.height - 2)
              ..lineTo(left + 24, bottom - 2)
              ..close())
          : Path(),
    );
    canvas
      ..drawPath(bubble.shift(const Offset(0, 3)), Paint()..color = line)
      ..drawPath(
        bubble.shift(const Offset(0, 3)),
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawPath(bubble, Paint()..color = fill)
      ..drawPath(
        bubble,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.fill != fill || old.line != line || old.tail != tail;
}
