import 'package:material_ui/material_ui.dart';

/// The room behind the pig at one time of the day. Not Figma variables yet.
@immutable
class SceneColors {
  const SceneColors({
    required this.wall,
    required this.stripe,
    required this.trim,
    required this.floor,
    required this.plank,
    required this.text,
  });

  final Color wall;

  /// On the wallpaper.
  final Color stripe;

  /// Between the wall and the floor.
  final Color trim;
  final Color floor;

  /// Between the boards of the floor.
  final Color plank;

  /// On the wall.
  final Color text;

  static SceneColors lerp(SceneColors a, SceneColors b, double t) {
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return SceneColors(
      wall: mix(a.wall, b.wall),
      stripe: mix(a.stripe, b.stripe),
      trim: mix(a.trim, b.trim),
      floor: mix(a.floor, b.floor),
      plank: mix(a.plank, b.plank),
      text: mix(a.text, b.text),
    );
  }
}
