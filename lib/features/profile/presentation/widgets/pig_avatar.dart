import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../gen/assets.gen.dart';
import '../../domain/entities/pig.dart';

/// The pig of a neighbour in its round frame. Decorative: the name is next
/// to it.
class PigAvatar extends StatelessWidget {
  const PigAvatar(this.pig, {super.key, this.size = 44});

  final Pig pig;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pigs = Assets.images.pigs;
    final image = switch (pig) {
      Pig.plain => pigs.plain,
      Pig.bandana => pigs.bandana,
      Pig.cleaner => pigs.cleaner,
      Pig.sleepy => pigs.sleepy,
    };
    return SvgPicture.asset(
      image.path,
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
  }
}
