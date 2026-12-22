import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Color tokens, named like the Figma variables («Хто миє? / Color»):
/// `bg/base` is [bgBase]. Screens read them through `context.colors` and
/// never use [AppPalette] or a raw color, so a second theme changes nothing
/// in them.
///
/// There is one theme for now, [light]. For the second one (neon, the
/// `Dark` mode of the Figma variables) see docs/architecture.md, «Теми».
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bgBase,
    required this.bgSurface,
    required this.bgInverse,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textOnAccent,
    required this.accentPrimary,
    required this.accentOrange,
    required this.accentSecondary,
    required this.accentHighlight,
    required this.accentTertiary,
    required this.borderDefault,
    required this.outline,
    required this.statusDanger,
  });

  /// `bg/base`. The screen background.
  final Color bgBase;

  /// `bg/surface`. Cards, the tab bar.
  final Color bgSurface;

  /// Dark buttons, the wheel button. Not a Figma variable yet.
  final Color bgInverse;

  /// `text/primary`.
  final Color textPrimary;

  /// `text/secondary`.
  final Color textSecondary;

  /// Icons of the tabs that are not open. Not a Figma variable yet.
  final Color textTertiary;

  /// `text/on-accent`. Text on the accent colors and on [bgInverse].
  final Color textOnAccent;

  /// `accent/primary`. The main button.
  final Color accentPrimary;

  /// The «your turn» card, open tab icons, the wheel. The screens use it next to
  /// [accentPrimary]; not a Figma variable yet.
  final Color accentOrange;

  /// `accent/secondary`.
  final Color accentSecondary;

  /// `accent/highlight`. Points.
  final Color accentHighlight;

  /// `accent/tertiary`.
  final Color accentTertiary;

  /// `border/default`. Quiet lines.
  final Color borderDefault;

  /// The thick comic line around cards and the pig. Not a Figma variable yet.
  final Color outline;

  /// `status/danger`.
  final Color statusDanger;

  static const light = AppColors(
    bgBase: AppPalette.cream50,
    bgSurface: AppPalette.white,
    bgInverse: AppPalette.ink900,
    textPrimary: AppPalette.ink900,
    textSecondary: AppPalette.ink500,
    textTertiary: AppPalette.ink400,
    textOnAccent: AppPalette.white,
    accentPrimary: AppPalette.coral500,
    accentOrange: AppPalette.orange500,
    accentSecondary: AppPalette.teal500,
    accentHighlight: AppPalette.yellow500,
    accentTertiary: AppPalette.violet500,
    borderDefault: AppPalette.cream200,
    outline: AppPalette.ink900,
    statusDanger: AppPalette.red500,
  );

  @override
  AppColors copyWith({
    Color? bgBase,
    Color? bgSurface,
    Color? bgInverse,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textOnAccent,
    Color? accentPrimary,
    Color? accentOrange,
    Color? accentSecondary,
    Color? accentHighlight,
    Color? accentTertiary,
    Color? borderDefault,
    Color? outline,
    Color? statusDanger,
  }) => AppColors(
    bgBase: bgBase ?? this.bgBase,
    bgSurface: bgSurface ?? this.bgSurface,
    bgInverse: bgInverse ?? this.bgInverse,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary,
    textOnAccent: textOnAccent ?? this.textOnAccent,
    accentPrimary: accentPrimary ?? this.accentPrimary,
    accentOrange: accentOrange ?? this.accentOrange,
    accentSecondary: accentSecondary ?? this.accentSecondary,
    accentHighlight: accentHighlight ?? this.accentHighlight,
    accentTertiary: accentTertiary ?? this.accentTertiary,
    borderDefault: borderDefault ?? this.borderDefault,
    outline: outline ?? this.outline,
    statusDanger: statusDanger ?? this.statusDanger,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      bgBase: mix(bgBase, other.bgBase),
      bgSurface: mix(bgSurface, other.bgSurface),
      bgInverse: mix(bgInverse, other.bgInverse),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      textOnAccent: mix(textOnAccent, other.textOnAccent),
      accentPrimary: mix(accentPrimary, other.accentPrimary),
      accentOrange: mix(accentOrange, other.accentOrange),
      accentSecondary: mix(accentSecondary, other.accentSecondary),
      accentHighlight: mix(accentHighlight, other.accentHighlight),
      accentTertiary: mix(accentTertiary, other.accentTertiary),
      borderDefault: mix(borderDefault, other.borderDefault),
      outline: mix(outline, other.outline),
      statusDanger: mix(statusDanger, other.statusDanger),
    );
  }
}

extension AppColorsContext on BuildContext {
  /// The color tokens of the current theme.
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ??
      (throw StateError('AppColors is missing from ThemeData.extensions.'));
}
