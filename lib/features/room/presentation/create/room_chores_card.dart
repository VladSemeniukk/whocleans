import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_switch.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../chores/domain/entities/chore.dart';
import '../../../chores/presentation/widgets/chore_text.dart';
import '../../../chores/presentation/widgets/points.dart';
import 'room_template.dart';

/// The chores of a new room: a tap on the points changes them, a tap on the
/// row leaves the chore out.
class RoomChoresCard extends StatelessWidget {
  const RoomChoresCard({
    super.key,
    required this.chores,
    required this.onChanged,
  });

  final List<TemplateChore> chores;
  final void Function(int index, TemplateChore chore) onChanged;

  @override
  Widget build(BuildContext context) => ComicCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (final (i, chore) in chores.indexed) ...[
          if (i > 0) Divider(height: 1, color: context.colors.borderDefault),
          _ChoreRow(chore, onChanged: (chore) => onChanged(i, chore)),
        ],
      ],
    ),
  );
}

class _ChoreRow extends StatelessWidget {
  const _ChoreRow(this.chore, {required this.onChanged});

  final TemplateChore chore;
  final ValueChanged<TemplateChore> onChanged;

  @override
  Widget build(BuildContext context) {
    final TemplateChore(:draft, :on) = chore;
    void toggle() => onChanged((draft: draft, on: !on));
    void nextPoints() {
      final next = (chorePoints.indexOf(draft.points) + 1) % chorePoints.length;
      onChanged((draft: draft.worth(chorePoints[next]), on: on));
    }

    return Opacity(
      opacity: on ? 1 : 0.5,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                container: true,
                enabled: true,
                toggled: on,
                child: Pressable(
                  onTap: toggle,
                  scale: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          draft.title,
                          style: AppTextStyles.bodyStrong.copyWith(
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          ChoreText.days(draft.schedule),
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Semantics(
              container: true,
              button: true,
              child: Pressable(
                onTap: on ? nextPoints : null,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 10, 5, 10),
                  child: PointsBadge(draft.points),
                ),
              ),
            ),
            ExcludeSemantics(
              child: Pressable(
                onTap: toggle,
                scale: 1,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(5, 12, 0, 12),
                  child: AppSwitch(value: on),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
