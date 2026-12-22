/// `space/*` from Figma («Хто миє? / Spacing»): `space/16` is [s16].
abstract final class AppSpacing {
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;

  /// The left and right margin of every screen.
  static const screen = 20.0;
}

/// `radius/*` from Figma.
abstract final class AppRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 28.0;

  /// Buttons and the tab bar: fully rounded ends.
  static const full = 999.0;
}
