import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Figma `Бульбашка Грязнюльки`: what the pig says. The tail at the bottom
/// left points at it.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble(this.text, {super.key});

  final String text;

  static const _tail = 14.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      painter: _BubblePainter(fill: c.bgSurface, line: c.outline),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10 + _tail),
        child: Text(
          text,
          style: AppTextStyles.heading.copyWith(
            fontSize: 16,
            color: c.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter({required this.fill, required this.line});

  final Color fill;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final bottom = size.height - SpeechBubble._tail;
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
      Path()
        ..moveTo(20, bottom - 2)
        ..lineTo(24, size.height - 2)
        ..lineTo(44, bottom - 2)
        ..close(),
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
      old.fill != fill || old.line != line;
}
