import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The texts on the screen that something else covers: an overflow the
/// framework does not report, for example in a list that is too short for
/// what is in it. Gives a line for each. What lies under one of [over] is
/// meant to: a list goes on under the tab bar.
List<String> coveredTexts(WidgetTester tester, {List<Finder> over = const []}) {
  final floating = [
    for (final finder in over)
      for (final element in finder.evaluate())
        _rectOf(element.renderObject! as RenderBox),
  ];
  final texts = <(String, Rect)>[];
  for (final element in find.byType(RichText).evaluate()) {
    if (!_isOnTop(element)) continue;
    final box = element.renderObject! as RenderParagraph;
    final text = box.text.toPlainText().trim();
    final rect = _visible(box);
    if (text.isEmpty || rect.isEmpty) continue;
    if (floating.any((bar) => bar.overlaps(rect))) continue;
    texts.add((text, rect));
  }
  return [
    for (final (i, (text, rect)) in texts.indexed)
      for (final (other, otherRect) in texts.skip(i + 1))
        if (_covers(rect, otherRect)) '«$text» and «$other»',
  ];
}

/// Whether no sheet and no page is over the one with [context].
bool _isOnTop(BuildContext context) {
  final route = ModalRoute.of(context);
  if (route == null) return true;
  return route.isCurrent && _isOnTop(route.navigator!.context);
}

/// A line box is taller than its letters, so a little is fine.
bool _covers(Rect a, Rect b) {
  final common = a.intersect(b);
  return common.width > 4 && common.height > 6;
}

Rect _rectOf(RenderBox box) =>
    MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size);

/// What the lists around it leave of [box].
Rect _visible(RenderBox box) {
  var rect = _rectOf(box);
  for (
    RenderObject? parent = box.parent;
    parent != null;
    parent = parent.parent
  ) {
    if (parent case final RenderBox viewport
        when parent is RenderAbstractViewport) {
      rect = rect.intersect(_rectOf(viewport));
      if (rect.width <= 0 || rect.height <= 0) return Rect.zero;
    }
  }
  return rect;
}

/// The words that do not fit on a line and go on on the next one.
List<String> brokenWords() => [
  for (final element in find.byType(RichText).evaluate())
    if (element.renderObject case final RenderParagraph box
        when _isOnTop(element))
      for (final word in RegExp(r'[^\s-]+').allMatches(box.text.toPlainText()))
        if (box
                .getBoxesForSelection(
                  TextSelection(baseOffset: word.start, extentOffset: word.end),
                )
                .map((line) => line.top.round())
                .toSet()
                .length >
            1)
          word[0]!,
];
