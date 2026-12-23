import 'package:material_ui/material_ui.dart';

/// A large text that gets smaller when its longest word is wider than the
/// place, instead of going on on the next line in the middle of the word.
class TitleText extends StatelessWidget {
  const TitleText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final word = painter.minIntrinsicWidth;
      painter.dispose();
      return Text(
        text,
        style: word <= box.maxWidth
            ? style
            // A little less: the widths of the letters are rounded.
            : style.apply(fontSizeFactor: box.maxWidth / word * 0.98),
      );
    },
  );
}
