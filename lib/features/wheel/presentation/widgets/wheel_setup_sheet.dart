import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/app_sheet.dart';
import '../../../../core/ui/widgets/choice_pill.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../chores/domain/entities/chore.dart';
import '../../../room/domain/entities/room.dart';

typedef WheelSetup = ({String choreId, Set<String> excluded});

/// What to spin for and who takes part. Not in Figma: made of its chips.
Future<WheelSetup?> showWheelSetupSheet(
  BuildContext context, {
  required List<Chore> chores,
  required List<Member> members,
  required WheelSetup setup,
}) => showAppSheet<WheelSetup>(
  context,
  builder: (_) => _Setup(chores: chores, members: members, setup: setup),
);

class _Setup extends StatefulWidget {
  const _Setup({
    required this.chores,
    required this.members,
    required this.setup,
  });

  final List<Chore> chores;
  final List<Member> members;
  final WheelSetup setup;

  @override
  State<_Setup> createState() => _SetupState();
}

class _SetupState extends State<_Setup> {
  late var _choreId = widget.setup.choreId;
  late final _excluded = {...widget.setup.excluded};

  @override
  Widget build(BuildContext context) {
    final enough =
        widget.members.where((it) => !_excluded.contains(it.id)).length > 1;
    Widget pills(List<Widget> children) =>
        Wrap(spacing: 6, runSpacing: 6, children: children);
    return AppSheet(
      spacing: AppSpacing.s16,
      children: [
        Text(LocaleKeys.wheel_what.tr(), style: AppTextStyles.title),
        pills([
          for (final chore in widget.chores)
            ChoicePill(
              label: chore.title,
              selected: chore.id == _choreId,
              onTap: () => setState(() => _choreId = chore.id),
            ),
        ]),
        Text(LocaleKeys.wheel_who.tr(), style: AppTextStyles.title),
        pills([
          for (final Member(:id, :name) in widget.members)
            ChoicePill(
              label: name,
              selected: !_excluded.contains(id),
              onTap: () => setState(() {
                if (!_excluded.remove(id)) _excluded.add(id);
              }),
            ),
        ]),
        if (!enough)
          Text(
            LocaleKeys.wheel_atLeastTwo.tr(),
            style: AppTextStyles.caption.copyWith(
              color: context.colors.statusDanger,
            ),
          ),
        AppButton(
          label: LocaleKeys.common_done.tr(),
          onTap: enough
              ? () =>
                    Navigator.of(context)
                        .pop((choreId: _choreId, excluded: _excluded))
              : null,
        ),
      ],
    );
  }
}
