import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/scene_colors.dart';
import '../../../../gen/assets.gen.dart';

/// What the clock of the user does to the room.
enum RoomLight {
  day,
  evening,
  night;

  factory RoomLight.at(DateTime local) => switch (local.hour) {
    >= 6 && < 17 => day,
    >= 17 && < 21 => evening,
    _ => night,
  };

  /// Of the wall, for what is drawn on it.
  Brightness get brightness =>
      this == night ? Brightness.dark : Brightness.light;

  SceneColors colors(BuildContext context) => switch (this) {
    day => context.colors.sceneDay,
    evening => context.colors.sceneEvening,
    night => context.colors.sceneNight,
  };

  SvgGenImage get window => switch (this) {
    day => Assets.images.room.windowDay,
    evening => Assets.images.room.windowEvening,
    night => Assets.images.room.windowNight,
  };
}
