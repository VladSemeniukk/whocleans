import 'package:material_ui/material_ui.dart';

import '../../../gen/fonts.gen.dart';

/// Text styles as the Figma screens use them: Fira Sans Extra Condensed for
/// titles, Manrope for the rest.
///
/// Letter spacing is 0 in Figma; without it Material adds its own.
///
/// They carry no color: the theme gives the default one, and a screen adds a
/// token with `copyWith(color: context.colors.textSecondary)`.
///
/// Manrope is a variable font: its weight comes from
/// [TextStyle.fontVariations], so use [AppTextWeight.weight] to change it.
abstract final class AppTextStyles {
  /// The title of a screen with one thought on it.
  static const hero = TextStyle(
    fontFamily: _heading,
    fontSize: 40,
    letterSpacing: 0,
    fontWeight: FontWeight.w900,
    height: 0.95,
  );

  /// The room name, a big title.
  static const display = TextStyle(
    fontFamily: _heading,
    fontSize: 34,
    letterSpacing: 0,
    fontWeight: FontWeight.w900,
    height: 1.1,
  );

  /// Screen titles.
  static const title = TextStyle(
    fontFamily: _heading,
    fontSize: 26,
    letterSpacing: 0,
    fontWeight: FontWeight.w900,
    height: 1.1,
  );

  /// Section titles.
  static const heading = TextStyle(
    fontFamily: _heading,
    fontSize: 22,
    letterSpacing: 0,
    fontWeight: FontWeight.w800,
    height: 1.1,
  );

  /// Buttons.
  static const button = TextStyle(
    fontFamily: _text,
    fontSize: 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
  );

  /// Names of chores and people.
  static const bodyStrong = TextStyle(
    fontFamily: _text,
    fontSize: 15,
    letterSpacing: 0,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
  );

  /// Running text.
  static const body = TextStyle(
    fontFamily: _text,
    fontSize: 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation.weight(500)],
    height: 1.45,
  );

  /// Chips, points, small buttons.
  static const label = TextStyle(
    fontFamily: _text,
    fontSize: 13,
    letterSpacing: 0,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
  );

  /// Details under a title.
  static const caption = TextStyle(
    fontFamily: _text,
    fontSize: 12,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation.weight(500)],
  );

  /// Labels of the tab bar; the open tab is w800.
  static const tab = TextStyle(
    fontFamily: _text,
    fontSize: 11,
    letterSpacing: 0,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation.weight(700)],
  );

  static const _heading = FontFamily.firaSansExtraCondensed;
  static const _text = FontFamily.manrope;
}

extension AppTextWeight on TextStyle {
  /// This style in another [weight], for static and variable fonts alike.
  TextStyle weight(FontWeight weight) => copyWith(
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
  );
}
