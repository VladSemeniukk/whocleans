import 'dart:math';

/// The geometry of a wheel with [count] equal sectors. The first one is
/// centered under the pointer at the angle 0, the rest go clockwise, and the
/// wheel turns clockwise as the angle grows. In radians.
abstract final class WheelTurn {
  static double sector(int count) => 2 * pi / count;

  /// The sector under the pointer when the wheel is turned by [angle].
  static int at(double angle, int count) =>
      (-angle / sector(count)).round() % count;

  /// Where the wheel stops: at [winner], [distance] or up to a full turn more
  /// away from [from]. A negative distance goes counterclockwise.
  ///
  /// [shift], from -1 to 1, is the place inside the sector. It keeps clear of
  /// the edges, so that the result is never in doubt.
  static double stop({
    required double from,
    required double distance,
    required int winner,
    required int count,
    double shift = 0,
  }) {
    const turn = 2 * pi;
    final target = (shift * 0.38 - winner) * sector(count);
    final least = from + distance;
    return distance < 0
        ? least - (least - target) % turn
        : least + (target - least) % turn;
  }
}
