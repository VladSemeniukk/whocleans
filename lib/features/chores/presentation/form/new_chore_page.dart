import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/result/failure.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../core/ui/widgets/setup_scaffold.dart';
import '../../../../core/ui/widgets/themed_svg.dart';
import '../../../../gen/assets.gen.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../room/domain/entities/room.dart';
import '../../domain/entities/chore.dart';
import '../../domain/entities/schedule.dart';
import 'icon_button_tile.dart';
import 'icon_sheet.dart';
import 'performer_picker.dart';
import 'points_picker.dart';
import 'schedule_picker.dart';
import 'title_field.dart';

/// Figma `v2-12 Нова справа`, without the photo and «several times a
/// day». Only fills in a [ChoreDraft]: a new room keeps it, a room that is
/// there already stores it.
class NewChorePage extends StatefulWidget {
  const NewChorePage({
    super.key,
    required this.members,
    required this.onSubmit,
    required this.onClose,
    this.busy = false,
    this.failure,
  });

  /// Who can do it. With one there is nobody to choose from.
  final List<Member> members;
  final ValueChanged<ChoreDraft> onSubmit;
  final VoidCallback onClose;
  final bool busy;
  final Failure? failure;

  @override
  State<NewChorePage> createState() => _NewChorePageState();
}

class _NewChorePageState extends State<NewChorePage> {
  final _title = TextEditingController();

  /// `null` while it follows the title.
  ChoreIcon? _picked;
  Schedule _schedule = EveryDays(DateTime.daysPerWeek);
  int _points = 3;
  Performer _performer = (assigneeId: null, byWheel: false);

  ChoreIcon get _icon => _picked ?? ChoreIcon.guess(_title.text);

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickIcon() async {
    FocusScope.of(context).unfocus();
    final icon = await showIconSheet(
      context,
      icon: _icon,
      guessed: _picked == null && _icon != ChoreIcon.other,
    );
    if (icon != null && mounted) setState(() => _picked = icon);
  }

  void _submit() => widget.onSubmit(
    ChoreDraft(
      title: _title.text.trim(),
      icon: _icon,
      points: _points,
      schedule: _schedule,
      assigneeId: _performer.assigneeId,
      byWheel: _performer.byWheel,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final guessed =
        _picked == null &&
        _title.text.trim().isNotEmpty &&
        _icon != ChoreIcon.other;
    return SetupScaffold(
      failure: widget.failure,
      actions: [
        AppButton(
          label: LocaleKeys.choreForm_submit.tr(args: ['$_points']),
          trailing: ThemedSvg(Assets.icons.coin, size: 18),
          kind: AppButtonKind.orange,
          busy: widget.busy,
          onTap: _title.text.trim().isEmpty ? null : _submit,
        ),
      ],
      children: [
        Row(
          spacing: AppSpacing.s12,
          children: [
            Semantics(
              container: true,
              button: true,
              label: LocaleKeys.common_close.tr(),
              child: Pressable(
                onTap: widget.onClose,
                scale: 0.9,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.bgMuted,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                LocaleKeys.choreForm_title.tr(),
                style: AppTextStyles.title.copyWith(fontSize: 30),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: c.bgMuted,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            spacing: 6,
            children: [
              ChoreIconButton(_icon, onTap: () => unawaited(_pickIcon())),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.choreForm_what.tr(),
                      style: AppTextStyles.caption.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    ChoreTitleField(
                      controller: _title,
                      hint: LocaleKeys.choreForm_whatHint.tr(),
                      autofocus: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (guessed) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            LocaleKeys.choreForm_iconHint.tr(),
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              color: c.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        SchedulePicker(
          schedule: _schedule,
          onChanged: (schedule) => setState(() => _schedule = schedule),
        ),
        const SizedBox(height: AppSpacing.s16),
        _label(LocaleKeys.choreForm_difficulty.tr()),
        PointsPicker(
          points: _points,
          onChanged: (points) => setState(() => _points = points),
        ),
        if (widget.members.length > 1) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            LocaleKeys.fair_needsConsent.tr(),
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          _label(LocaleKeys.choreForm_who.tr()),
          PerformerPicker(
            members: widget.members,
            performer: _performer,
            onChanged: (value) => setState(() => _performer = value),
          ),
        ],
      ],
    );
  }

  static Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: AppTextStyles.bodyStrong.copyWith(fontSize: 14)),
  );
}
