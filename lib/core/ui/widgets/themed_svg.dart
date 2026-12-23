import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../gen/assets.gen.dart';
import '../theme/app_colors.dart';

/// A multicolor icon from Figma in the colors of the current theme. The SVG
/// files keep their Figma colors; each is replaced by its token here, so the
/// second theme needs no second set of files.
///
/// Decorative: the text next to it speaks for it.
class ThemedSvg extends StatelessWidget {
  const ThemedSvg(this.image, {super.key, required this.size, this.height});

  final SvgGenImage image;

  /// The width, and the height too unless [height] is given.
  final double size;

  /// For a picture that is not square: it must have the proportions of the
  /// file, or it comes out too big.
  final double? height;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    image.path,
    width: size,
    height: height ?? size,
    colorMapper: _TokenColors(context.colors),
    excludeFromSemantics: true,
  );
}

@immutable
class _TokenColors extends ColorMapper {
  const _TokenColors(this.tokens);

  final AppColors tokens;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => switch (color.toARGB32()) {
    0xFF1D1A2B => tokens.outline,
    0xFFFF7A45 => tokens.accentOrange,
    0xFFFFD23F => tokens.accentHighlight,
    0xFFFF4F7B => tokens.statusOverdue,
    0xFF8E8AA3 => tokens.textTertiary,
    _ => color,
  };

  // The picture cache compares mappers: without this every rebuild would
  // parse the file again.
  @override
  bool operator ==(Object other) =>
      other is _TokenColors && other.tokens == tokens;

  @override
  int get hashCode => tokens.hashCode;
}
