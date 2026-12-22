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
    required this.bgMuted,
    required this.bgInverse,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textOnAccent,
    required this.accentPrimary,
    required this.accentOrange,
    required this.accentSecondary,
    required this.accentSecondarySoft,
    required this.accentHighlight,
    required this.accentTertiary,
    required this.accentTertiarySoft,
    required this.borderDefault,
    required this.outline,
    required this.statusDanger,
    required this.statusDangerSoft,
  });

  /// `bg/base`. The screen background.
  final Color bgBase;

  /// `bg/surface`. Cards, the tab bar.
  final Color bgSurface;

  /// Text fields, quiet buttons, the empty part of a progress bar. Not a Figma
  /// variable yet.
  final Color bgMuted;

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

  /// The invite card. Not a Figma variable yet.
  final Color accentSecondarySoft;

  /// `accent/highlight`. Points.
  final Color accentHighlight;

  /// `accent/tertiary`.
  final Color accentTertiary;

  /// The circle behind the pig. Not a Figma variable yet.
  final Color accentTertiarySoft;

  /// `border/default`. Quiet lines.
  final Color borderDefault;

  /// The thick comic line around cards and the pig. Not a Figma variable yet.
  final Color outline;

  /// `status/danger`.
  final Color statusDanger;

  /// What a dangerous action leads to. Not a Figma variable yet.
  final Color statusDangerSoft;

  static const light = AppColors(
    bgBase: AppPalette.cream50,
    bgSurface: AppPalette.white,
    bgMuted: AppPalette.cream100,
    bgInverse: AppPalette.ink900,
    textPrimary: AppPalette.ink900,
    textSecondary: AppPalette.ink500,
    textTertiary: AppPalette.ink400,
    textOnAccent: AppPalette.white,
    accentPrimary: AppPalette.coral500,
    accentOrange: AppPalette.orange500,
    accentSecondary: AppPalette.teal500,
    accentSecondarySoft: AppPalette.teal100,
    accentHighlight: AppPalette.yellow500,
    accentTertiary: AppPalette.violet500,
    accentTertiarySoft: AppPalette.violet100,
    borderDefault: AppPalette.cream200,
    outline: AppPalette.ink900,
    statusDanger: AppPalette.red500,
    statusDangerSoft: AppPalette.red100,
  );

  @override
  AppColors copyWith({
    Color? bgBase,
    Color? bgSurface,
    Color? bgMuted,
    Color? bgInverse,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textOnAccent,
    Color? accentPrimary,
    Color? accentOrange,
    Color? accentSecondary,
    Color? accentSecondarySoft,
    Color? accentHighlight,
    Color? accentTertiary,
    Color? accentTertiarySoft,
    Color? borderDefault,
    Color? outline,
    Color? statusDanger,
    Color? statusDangerSoft,
  }) => AppColors(
    bgBase: bgBase ?? this.bgBase,
    bgSurface: bgSurface ?? this.bgSurface,
    bgMuted: bgMuted ?? this.bgMuted,
    bgInverse: bgInverse ?? this.bgInverse,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary,
    textOnAccent: textOnAccent ?? this.textOnAccent,
    accentPrimary: accentPrimary ?? this.accentPrimary,
    accentOrange: accentOrange ?? this.accentOrange,
    accentSecondary: accentSecondary ?? this.accentSecondary,
    accentSecondarySoft: accentSecondarySoft ?? this.accentSecondarySoft,
    accentHighlight: accentHighlight ?? this.accentHighlight,
    accentTertiary: accentTertiary ?? this.accentTertiary,
    accentTertiarySoft: accentTertiarySoft ?? this.accentTertiarySoft,
    borderDefault: borderDefault ?? this.borderDefault,
    outline: outline ?? this.outline,
    statusDanger: statusDanger ?? this.statusDanger,
    statusDangerSoft: statusDangerSoft ?? this.statusDangerSoft,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      bgBase: mix(bgBase, other.bgBase),
      bgSurface: mix(bgSurface, other.bgSurface),
      bgMuted: mix(bgMuted, other.bgMuted),
      bgInverse: mix(bgInverse, other.bgInverse),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textTertiary: mix(textTertiary, other.textTertiary),
      textOnAccent: mix(textOnAccent, other.textOnAccent),
      accentPrimary: mix(accentPrimary, other.accentPrimary),
      accentOrange: mix(accentOrange, other.accentOrange),
      accentSecondary: mix(accentSecondary, other.accentSecondary),
      accentSecondarySoft: mix(accentSecondarySoft, other.accentSecondarySoft),
      accentHighlight: mix(accentHighlight, other.accentHighlight),
      accentTertiary: mix(accentTertiary, other.accentTertiary),
      accentTertiarySoft: mix(accentTertiarySoft, other.accentTertiarySoft),
      borderDefault: mix(borderDefault, other.borderDefault),
      outline: mix(outline, other.outline),
      statusDanger: mix(statusDanger, other.statusDanger),
      statusDangerSoft: mix(statusDangerSoft, other.statusDangerSoft),
    );
  }
}

extension AppColorsContext on BuildContext {
  /// The color tokens of the current theme.
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ??
      (throw StateError('AppColors is missing from ThemeData.extensions.'));
}
