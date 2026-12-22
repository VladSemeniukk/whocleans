import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/pig_scene.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../chores/domain/chore_board.dart';
import '../../../room/domain/entities/room.dart';
import 'cleanliness.dart';
import 'roommates.dart';

/// The top of the home screen: the room, and the pig that tells how clean it
/// is today.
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
    final c = context.colors;
    final done = board.doneToday.length;
    final total = done + board.today.length;
    final (pig, text) = _pig();
    return CustomPaint(
      painter: _ScenePainter(c),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s16,
            AppSpacing.screen,
            AppSpacing.s32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              Row(
                spacing: AppSpacing.s12,
                children: [
                  Expanded(
                    child: Text(room.name, style: AppTextStyles.display),
                  ),
                  Roommates(room.members, onTap: onRoom),
                ],
              ),
              if (total > 0) Cleanliness(done: done, total: total),
              Center(
                child: SizedBox(
                  width: 300,
                  child: PigScene(pig: pig, text: text, size: 160),
                ),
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

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.colors);

  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    void oval(Rect rect, Color color) =>
        canvas.drawOval(rect, Paint()..color = color);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(
        Offset.zero & size,
        Paint()..color = colors.accentSecondarySoft,
      );
    // Measured on a 390 wide screen, the floor from the bottom.
    final x = size.width / 390;
    oval(Rect.fromLTWH(-60 * x, 40, 200 * x, 160), colors.sceneBlob);
    oval(Rect.fromLTWH(250 * x, 10, 190 * x, 170), colors.scenePink);
    oval(Rect.fromLTWH(290 * x, 150, 140 * x, 120), colors.sceneBlob);
    oval(
      Rect.fromLTWH(-85 * x, size.height - 116, 560 * x, 260),
      colors.sceneFloor,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.colors != colors;
}
