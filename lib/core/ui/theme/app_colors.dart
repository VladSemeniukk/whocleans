import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'scene_colors.dart';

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
    required this.bgHighlight,
    required this.accentOrangeSoft,
    required this.accentOrangeMuted,
    required this.accentSecondaryFaint,
    required this.accentTertiaryMuted,
    required this.accentHighlightSoft,
    required this.accentTertiaryFaint,
    required this.accentSecondaryMuted,
    required this.sceneDay,
    required this.sceneEvening,
    required this.sceneNight,
    required this.statusOverdue,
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

  /// My own chores in the week list. Not a Figma variable yet.
  final Color bgHighlight;

  /// The chosen difficulty. Not a Figma variable yet.
  final Color accentOrangeSoft;

  /// A card of a swap. Not a Figma variable yet.
  final Color accentOrangeMuted;

  /// The summary of a schedule, a chore icon. Not a Figma variable yet.
  final Color accentSecondaryFaint;

  /// The family template. Not a Figma variable yet.
  final Color accentTertiaryMuted;

  /// The happy card of a day when all is done. Not a Figma variable yet.
  final Color accentHighlightSoft;

  /// The card of a room without chores. Not a Figma variable yet.
  final Color accentTertiaryFaint;

  /// A card of a swap. Not a Figma variable yet.
  final Color accentSecondaryMuted;

  /// The room behind the pig on the home screen.
  final SceneColors sceneDay;
  final SceneColors sceneEvening;
  final SceneColors sceneNight;

  /// The outline of a late chore. Not a Figma variable yet.
  final Color statusOverdue;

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
    bgHighlight: AppPalette.orange50,
    accentOrangeSoft: AppPalette.orange200,
    accentOrangeMuted: AppPalette.orange300,
    accentSecondaryFaint: AppPalette.teal50,
    accentTertiaryMuted: AppPalette.violet300,
    accentHighlightSoft: AppPalette.yellow50,
    accentTertiaryFaint: AppPalette.violet50,
    accentSecondaryMuted: AppPalette.teal300,
    sceneDay: SceneColors(
      wall: AppPalette.teal100,
      stripe: AppPalette.teal150,
      trim: AppPalette.white,
      floor: AppPalette.wood300,
      plank: AppPalette.wood400,
      text: AppPalette.ink900,
    ),
    sceneEvening: SceneColors(
      wall: AppPalette.peach100,
      stripe: AppPalette.peach200,
      trim: AppPalette.white,
      floor: AppPalette.wood350,
      plank: AppPalette.wood500,
      text: AppPalette.ink900,
    ),
    sceneNight: SceneColors(
      wall: AppPalette.night600,
      stripe: AppPalette.night500,
      trim: AppPalette.violet100,
      floor: AppPalette.plum400,
      plank: AppPalette.plum500,
      text: AppPalette.white,
    ),
    statusOverdue: AppPalette.pink500,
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
    Color? bgHighlight,
    Color? accentOrangeSoft,
    Color? accentOrangeMuted,
    Color? accentSecondaryFaint,
    Color? accentTertiaryMuted,
    Color? accentHighlightSoft,
    Color? accentTertiaryFaint,
    Color? accentSecondaryMuted,
    SceneColors? sceneDay,
    SceneColors? sceneEvening,
    SceneColors? sceneNight,
    Color? statusOverdue,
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
    bgHighlight: bgHighlight ?? this.bgHighlight,
    accentOrangeSoft: accentOrangeSoft ?? this.accentOrangeSoft,
    accentOrangeMuted: accentOrangeMuted ?? this.accentOrangeMuted,
    accentSecondaryFaint: accentSecondaryFaint ?? this.accentSecondaryFaint,
    accentTertiaryMuted: accentTertiaryMuted ?? this.accentTertiaryMuted,
    accentHighlightSoft: accentHighlightSoft ?? this.accentHighlightSoft,
    accentTertiaryFaint: accentTertiaryFaint ?? this.accentTertiaryFaint,
    accentSecondaryMuted: accentSecondaryMuted ?? this.accentSecondaryMuted,
    sceneDay: sceneDay ?? this.sceneDay,
    sceneEvening: sceneEvening ?? this.sceneEvening,
    sceneNight: sceneNight ?? this.sceneNight,
    statusOverdue: statusOverdue ?? this.statusOverdue,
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
      bgHighlight: mix(bgHighlight, other.bgHighlight),
      accentOrangeSoft: mix(accentOrangeSoft, other.accentOrangeSoft),
      accentOrangeMuted: mix(accentOrangeMuted, other.accentOrangeMuted),
      accentSecondaryFaint: mix(
        accentSecondaryFaint,
        other.accentSecondaryFaint,
      ),
      accentTertiaryMuted: mix(accentTertiaryMuted, other.accentTertiaryMuted),
      accentHighlightSoft: mix(accentHighlightSoft, other.accentHighlightSoft),
      accentTertiaryFaint: mix(accentTertiaryFaint, other.accentTertiaryFaint),
      accentSecondaryMuted: mix(
        accentSecondaryMuted,
        other.accentSecondaryMuted,
      ),
      sceneDay: SceneColors.lerp(sceneDay, other.sceneDay, t),
      sceneEvening: SceneColors.lerp(sceneEvening, other.sceneEvening, t),
      sceneNight: SceneColors.lerp(sceneNight, other.sceneNight, t),
      statusOverdue: mix(statusOverdue, other.statusOverdue),
    );
  }
}

extension AppColorsContext on BuildContext {
  /// The color tokens of the current theme.
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ??
      (throw StateError('AppColors is missing from ThemeData.extensions.'));
}
