import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/scene_colors.dart';
import '../../../../core/ui/widgets/speech_bubble.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import 'room_light.dart';

/// The room of the pig, without the wall and the floor: [RoomPainter] draws
/// them, up to the top of the screen. The place of each thing is measured on
/// a [_width] wide screen, from the bottom.
class PigRoom extends StatelessWidget {
  const PigRoom({
    super.key,
    required this.pig,
    required this.text,
    required this.light,
    required this.mess,
    required this.late,
    required this.shiny,
    this.sign,
  });

  final SvgGenImage pig;

  /// What the pig says.
  final String text;
  final RoomLight light;

  /// How many things lie around, up to [maxMess].
  final int mess;

  /// It is not just untidy any more: the plant is dying, and it smells.
  final bool late;
  final bool shiny;

  /// Above the window.
  final Widget? sign;

  static const maxMess = 3;
  static const _width = 390.0;

  static double scaleOf(double width) => min(width / _width, 1.3);

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // The bubble has no room for more: the words would break.
    maxScaleFactor: 1.5,
    child: LayoutBuilder(
      builder: (context, box) => _build(scaleOf(box.maxWidth)),
    ),
  );

  Widget _build(double k) {
    final room = Assets.images.room;

    Widget thing(
      SvgGenImage image,
      double left,
      double bottom,
      double width,
      double height, {
      bool? shown,
    }) {
      final picture = ThemedSvg(image, size: width * k, height: height * k);
      return Positioned(
        left: left * k,
        bottom: bottom * k,
        child: shown == null
            ? picture
            : AnimatedScale(
                scale: shown ? 1 : 0,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutBack,
                child: picture,
              ),
      );
    }

    return Center(
      heightFactor: 1,
      child: SizedBox(
        width: _width * k,
        child: Stack(
          children: [
            thing(light.window, 10, 87, 110, 100),
            if (light == RoomLight.night)
              Positioned(left: 310 * k, bottom: 88 * k, child: _Glow(84 * k)),
            thing(late ? room.tableWilted : room.table, 288, 36, 84, 134),
            thing(room.rug, 52, 0, 256, 48),
            thing(room.sock, 26, 30, 40, 38, shown: mess > 0),
            thing(room.pizza, 254, 14, 60, 32, shown: mess > 1),
            thing(room.dust, 72, 10, 36, 24, shown: mess > 2),
            Positioned(
              left: 96 * k,
              bottom: 22 * k,
              child: pig.svg(width: 168 * k, excludeFromSemantics: true),
            ),
            thing(room.smell, 52, 66, 20, 25, shown: late && mess > 0),
            thing(room.smell, 282, 46, 20, 25, shown: late && mess > 1),
            thing(room.spark, 78, 146, 26, 26, shown: shiny),
            thing(room.spark, 254, 82, 30, 30, shown: shiny),
            thing(room.spark, 268, 38, 20, 20, shown: shiny),
            // These two may need more height: the room grows for them.
            Padding(
              padding: EdgeInsets.only(left: 20 * k, bottom: 190 * k),
              child: SizedBox(
                width: 196 * k,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: FittedBox(fit: BoxFit.scaleDown, child: sign),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 222 * k, bottom: 140 * k),
              child: SizedBox(
                width: 156 * k,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: SpeechBubble(text),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Of the lamp.
class _Glow extends StatelessWidget {
  const _Glow(this.size);

  final double size;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.accentHighlight;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.6),
            color.withValues(alpha: 0.25),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.6, 1],
        ),
      ),
    );
  }
}

/// The wallpaper and the wooden floor.
class RoomPainter extends CustomPainter {
  const RoomPainter({required this.colors, required this.line});

  final SceneColors colors;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final k = PigRoom.scaleOf(size.width);
    final floor = size.height - 68 * k;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = colors.wall);

    final stripe = Paint()..color = colors.stripe;
    for (var x = 8 * k; x < size.width; x += 44 * k) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 22 * k, floor), stripe);
    }

    canvas.drawRect(
      Rect.fromLTRB(0, floor, size.width, size.height),
      Paint()..color = colors.floor,
    );
    final plank = Paint()
      ..color = colors.plank
      ..strokeWidth = 2.5 * k;
    for (final (row, bottom) in [38 * k, 8 * k].indexed) {
      final y = size.height - bottom;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), plank);
      for (var x = (row.isEven ? 40 : 95) * k; x < size.width; x += 135 * k) {
        canvas.drawLine(Offset(x, y - 30 * k), Offset(x, y), plank);
      }
    }

    final trim = Rect.fromLTRB(
      -4,
      size.height - 80 * k,
      size.width + 4,
      size.height - 66 * k,
    );
    canvas
      ..drawRect(trim, Paint()..color = colors.trim)
      ..drawRect(
        trim,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * k,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(RoomPainter old) =>
      old.colors != colors || old.line != line;
}
