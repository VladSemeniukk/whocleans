import 'package:material_ui/material_ui.dart';

import '../../../gen/assets.gen.dart';
import 'speech_bubble.dart';

/// The big pig with a bubble at its ear. The bubble grows upwards, so a long
/// or a large text never covers the face.
class PigScene extends StatelessWidget {
  const PigScene({
    super.key,
    required this.pig,
    required this.text,
    this.blob,
    this.size = 180,
  });

  final SvgGenImage pig;
  final String text;

  /// The circle behind the pig.
  final Color? blob;
  final double size;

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
      ],
    );
  }
}
