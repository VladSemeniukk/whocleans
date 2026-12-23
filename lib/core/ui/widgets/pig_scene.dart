import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../gen/assets.gen.dart';
import '../theme/app_colors.dart';
import 'speech_bubble.dart';
import 'themed_svg.dart';

/// The big pig with a bubble at its ear. The bubble grows upwards, so a long
/// or a large text never covers the face.
class PigScene extends StatelessWidget {
  const PigScene({
    super.key,
    required this.pig,
    required this.text,
    this.blob,
    this.size = 180,
    this.sticker,
  });

  final SvgGenImage pig;
  final String text;

  /// The circle behind the pig.
  final Color? blob;
  final double size;

  /// A round sticker at the feet of the pig.
  final SvgGenImage? sticker;

  @override
  Widget build(BuildContext context) {
    final inset = blob == null ? 0.0 : 10.0;
    final height = size + 2 * inset;
    return Stack(
      children: [
        Positioned(
          left: 0,
          bottom: 0,
          child: Container(
            width: height,
            height: height,
            padding: EdgeInsets.all(inset),
            decoration: BoxDecoration(shape: BoxShape.circle, color: blob),
            child: pig.svg(excludeFromSemantics: true),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: size * 0.77, bottom: size * 0.8 - 14),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: SpeechBubble(text),
            ),
          ),
        ),
        if (sticker case final sticker?)
          Positioned(left: height * 0.81, bottom: 4, child: _Sticker(sticker)),
      ],
    );
  }
}

class _Sticker extends StatelessWidget {
  const _Sticker(this.icon);

  final SvgGenImage icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Transform.rotate(
      angle: 10 * pi / 180,
      child: Container(
        width: 58,
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.bgSurface,
          border: Border.all(color: c.outline, width: 2),
          boxShadow: [BoxShadow(color: c.outline, offset: const Offset(0, 3))],
        ),
        child: ThemedSvg(icon, size: 28),
      ),
    );
  }
}
