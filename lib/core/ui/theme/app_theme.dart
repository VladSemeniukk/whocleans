import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../gen/fonts.gen.dart';
import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_text_styles.dart';

/// The app themes, built from the tokens. Material widgets that are not
/// restyled by our own components still get our colors and fonts from here.
abstract final class AppTheme {
  static final light = _build(AppColors.light, Brightness.light);

  /// The status and navigation bars over a screen of [background]: both
  /// transparent, with icons that read on it.
  static SystemUiOverlayStyle systemOverlay(Brightness background) {
    final icons = background == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      // iOS: the brightness of what is under the status bar.
      statusBarBrightness: background,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.accentPrimary,
      onPrimary: colors.textOnAccent,
      secondary: colors.accentSecondary,
      onSecondary: colors.textOnAccent,
      tertiary: colors.accentTertiary,
      onTertiary: colors.textOnAccent,
      error: colors.statusDanger,
      onError: colors.textOnAccent,
      surface: colors.bgSurface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.outline,
      outlineVariant: colors.borderDefault,
      inverseSurface: colors.bgInverse,
      onInverseSurface: colors.textOnAccent,
    );

    final textTheme = const TextTheme(
      displayLarge: AppTextStyles.display,
      displayMedium: AppTextStyles.display,
      displaySmall: AppTextStyles.display,
      headlineLarge: AppTextStyles.title,
      headlineMedium: AppTextStyles.title,
      headlineSmall: AppTextStyles.title,
      titleLarge: AppTextStyles.title,
      titleMedium: AppTextStyles.heading,
      titleSmall: AppTextStyles.bodyStrong,
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.body,
      bodySmall: AppTextStyles.caption,
      labelLarge: AppTextStyles.button,
      labelMedium: AppTextStyles.label,
      labelSmall: AppTextStyles.caption,
    ).apply(bodyColor: colors.textPrimary, displayColor: colors.textPrimary);

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: FontFamily.manrope,
      textTheme: textTheme,
      scaffoldBackgroundColor: colors.bgBase,
      canvasColor: colors.bgBase,
      dividerColor: colors.borderDefault,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bgBase,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: AppSpacing.screen,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: systemOverlay(brightness),
      ),
      // Figma `Тост`.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.bgInverse,
        contentTextStyle: AppTextStyles.bodyStrong.copyWith(
          fontSize: 14,
          color: colors.textOnAccent,
        ),
        insetPadding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.s16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      extensions: [colors],
    );
  }
}
