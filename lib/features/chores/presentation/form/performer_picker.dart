import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/choice_pill.dart';
import '../../../../core/ui/widgets/comic_card.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../room/domain/entities/room.dart';

/// Who does a chore: always [assigneeId], the wheel each time, or turns when
/// it is neither.
typedef Performer = ({String? assigneeId, bool byWheel});

/// Turns, the wheel, or always one neighbour.
class PerformerPicker extends StatelessWidget {
  const PerformerPicker({
    super.key,
    required this.members,
    required this.performer,
    required this.onChanged,
  });

  final List<Member> members;

  final Performer performer;
  final ValueChanged<Performer> onChanged;

  @override
  Widget build(BuildContext context) {
    final (:assigneeId, :byWheel) = performer;
    final fixed = members.any((member) => member.id == assigneeId);
    void pick(String? id) => onChanged((assigneeId: id, byWheel: false));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        ComicCard(
          radius: 20,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _Option(
                title: LocaleKeys.choreForm_queue.tr(),
                details: LocaleKeys.choreForm_queueDetails.tr(),
                selected: !fixed && !byWheel,
                onTap: () => pick(null),
              ),
              Divider(height: 1, color: context.colors.borderDefault),
              _Option(
                title: LocaleKeys.choreForm_wheel.tr(),
                details: LocaleKeys.choreForm_wheelDetails.tr(),
                selected: byWheel,
                onTap: () => onChanged((assigneeId: null, byWheel: true)),
              ),
              Divider(height: 1, color: context.colors.borderDefault),
              _Option(
                title: LocaleKeys.choreForm_person.tr(),
                details: LocaleKeys.choreForm_personDetails.tr(),
                selected: fixed,
                onTap: () => pick(fixed ? assigneeId : members.first.id),
              ),
            ],
          ),
        ),
        if (fixed)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final member in members)
                ChoicePill(
                  label: member.name,
                  selected: member.id == assigneeId,
                  onTap: () => pick(member.id),
                ),
            ],
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.title,
    required this.details,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String details;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      enabled: true,
      checked: selected,
      child: Pressable(
        onTap: onTap,
        scale: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
                    ),
                    Text(
                      details,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 11,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? c.accentOrange : null,
                  border: Border.all(
                    color: selected ? c.outline : c.borderDefault,
                    width: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
