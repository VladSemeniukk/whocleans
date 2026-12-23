import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/theme/app_theme.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../chores/domain/chore_board.dart';
import '../../../room/domain/entities/room.dart';
import 'cleanliness.dart';
import 'pig_room.dart';
import 'room_light.dart';
import 'roommates.dart';

/// The top of the home screen: the room as the chores of today leave it, and
/// the pig that tells about them. Each chore that is not done yet leaves a
/// thing on the floor.
class HomeScene extends StatelessWidget {
  const HomeScene({
    super.key,
    required this.room,
    required this.board,
    required this.onRoom,
  });

  final Room room;
  final ChoreBoard board;
  final VoidCallback onRoom;

  @override
  Widget build(BuildContext context) {
    final light = RoomLight.at(board.now);
    final colors = light.colors(context);
    final left = board.today.length;
    final done = board.doneToday.length;
    final (pig, text) = _pig();
    return AnnotatedRegion(
      value: AppTheme.systemOverlay(light.brightness),
      child: CustomPaint(
        painter: RoomPainter(colors: colors, line: context.colors.outline),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s16,
                  AppSpacing.screen,
                  0,
                ),
                child: Row(
                  spacing: AppSpacing.s12,
                  children: [
                    Expanded(
                      child: Text(
                        room.name,
                        style: AppTextStyles.display.copyWith(
                          color: colors.text,
                        ),
                      ),
                    ),
                    Roommates(room.members, onTap: onRoom),
                  ],
                ),
              ),
              PigRoom(
                pig: pig,
                text: text,
                light: light,
                mess: left,
                late: board.overdue.isNotEmpty,
                shiny: left == 0 && done > 0,
                sign: left + done == 0
                    ? null
                    : Cleanliness(done: done, total: left + done),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (SvgGenImage, String) _pig() {
    final pigs = Assets.images.pigs;
    final left = board.today.length;
    if (board.members.length == 1) {
      return (pigs.hero, LocaleKeys.home_alone.tr());
    }
    if (board.chores.isEmpty && board.done.isEmpty) {
      return (pigs.hero, LocaleKeys.home_noChores.tr());
    }
    if (board.overdue.isNotEmpty) {
      return (pigs.surprised, LocaleKeys.home_late.tr());
    }
    if (left == 0) {
      return board.doneToday.isEmpty
          ? (pigs.asleep, LocaleKeys.home_free.tr())
          : (pigs.hero, LocaleKeys.home_clean.tr());
    }
    return (
      pigs.hero,
      board.doneToday.isNotEmpty && left <= 2
          ? LocaleKeys.home_almost.plural(left)
          : LocaleKeys.home_left.plural(left),
    );
  }
}
