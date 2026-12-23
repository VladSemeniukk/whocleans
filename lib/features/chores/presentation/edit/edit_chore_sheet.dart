import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/failure_text.dart';
import '../../../../core/ui/submit_cubit.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/app_sheet.dart';
import '../../../../core/ui/widgets/confirm_sheet.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/chore.dart';
import '../form/icon_button_tile.dart';
import '../form/icon_sheet.dart';
import '../form/performer_picker.dart';
import '../form/points_picker.dart';
import '../form/schedule_picker.dart';
import '../form/title_field.dart';
import '../save_chore_cubit.dart';
import '../widgets/chore_text.dart';
import '../widgets/points.dart';
import 'pause_picker.dart';
import 'picker_sheet.dart';

/// Figma `v2-52 Картка справи`. Nothing is stored until «Зберегти».
Future<void> showEditChoreSheet(
  BuildContext context, {
  required Chore chore,
  required ChoreBoard board,
  required String roomId,
  required SaveChoreCubit Function() newCubit,
}) => showAppSheet<void>(
  context,
  builder: (_) => BlocProvider(
    create: (_) => newCubit(),
    child: _EditChoreSheet(chore: chore, board: board, roomId: roomId),
  ),
);

class _EditChoreSheet extends StatefulWidget {
  const _EditChoreSheet({
    required this.chore,
    required this.board,
    required this.roomId,
  });

  final Chore chore;
  final ChoreBoard board;
  final String roomId;

  @override
  State<_EditChoreSheet> createState() => _EditChoreSheetState();
}

class _EditChoreSheetState extends State<_EditChoreSheet> {
  late final _title = TextEditingController(text: widget.chore.title);
  late var _icon = widget.chore.icon;
  late var _points = widget.chore.shownPoints;

  late final _swapped = widget.board.isSwapped(widget.chore);

  /// The wheel has decided about this time, or it was swapped, so it stays.
  late final _locked =
      _swapped || widget.board.decisionOf(widget.chore) != null;
  late var _schedule = widget.chore.schedule;
  late Performer _performer = (
    assigneeId: widget.chore.assigneeId,
    byWheel: widget.chore.byWheel,
  );

  // One that is over counts as none.
  late final _oldPause = widget.chore.isPaused(widget.board.now)
      ? widget.chore.pausedUntil
      : null;
  late var _pause = _oldPause;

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

  void _save() => unawaited(
    context.read<SaveChoreCubit>().save(
      roomId: widget.roomId,
      chore: widget.chore.edited(
        title: _title.text.trim(),
        icon: _icon,
        points: _points,
        schedule: _schedule,
        assigneeId: _performer.assigneeId,
        byWheel: _performer.byWheel,
        // An old pause left as it was does not move the deadline.
        pausedUntil: _pause == _oldPause ? widget.chore.pausedUntil : _pause,
        now: DateTime.now(),
        myId: widget.board.myId,
        alone: widget.board.alone,
      ),
    ),
  );

  Future<void> _delete() async {
    final cubit = context.read<SaveChoreCubit>();
    final confirmed = await showConfirmSheet(
      context,
      title: LocaleKeys.choreEdit_deleteTitle.tr(args: [widget.chore.title]),
      consequences: [
        LocaleKeys.choreEdit_deleteForAll.tr(),
        LocaleKeys.choreEdit_deletePoints.tr(),
      ],
      confirm: LocaleKeys.choreEdit_delete.tr(),
      cancel: LocaleKeys.choreEdit_keep.tr(),
    );
    if (confirmed) {
      await cubit.delete(roomId: widget.roomId, id: widget.chore.id);
    }
  }

  Future<void> _pickIcon() async {
    final icon = await showIconSheet(context, icon: _icon);
    if (icon != null && mounted) setState(() => _icon = icon);
  }

  Future<void> _pickSchedule() async {
    final picked = await showPickerSheet(
      context,
      title: LocaleKeys.choreEdit_schedule.tr(),
      value: _schedule,
      builder: (value, onChanged) =>
          SchedulePicker(schedule: value, onChanged: onChanged),
    );
    if (picked case (final value,) when mounted) {
      setState(() => _schedule = value);
    }
  }

  Future<void> _pickPerformer() async {
    final picked = await showPickerSheet(
      context,
      title: LocaleKeys.choreForm_who.tr(),
      value: _performer,
      builder: (value, onChanged) => PerformerPicker(
        members: widget.board.members,
        performer: value,
        onChanged: onChanged,
      ),
    );
    if (picked case (final value,) when mounted) {
      setState(() => _performer = value);
    }
  }

  Future<void> _pickPoints() async {
    final picked = await showPickerSheet(
      context,
      title: LocaleKeys.choreEdit_difficulty.tr(),
      value: _points,
      builder: (value, onChanged) =>
          PointsPicker(points: value, onChanged: onChanged),
    );
    if (picked case (final value,) when mounted) {
      setState(() => _points = value);
    }
  }

  /// More points need a neighbour.
  String? get _pointsNote =>
      widget.board.alone ||
          _points <= widget.chore.points ||
          (_points == widget.chore.shownPoints && widget.chore.offer == null)
      ? null
      : LocaleKeys.fair_pendingNote.tr(args: ['$_points']);

  static Widget _note(BuildContext context, String text) => Text(
    text,
    style: AppTextStyles.caption.copyWith(
      fontSize: 11,
      color: context.colors.textSecondary,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<SaveChoreCubit>().state;
    final board = widget.board;
    final author = board.member(widget.chore.createdBy)?.name;
    final order = _performer.byWheel
        ? LocaleKeys.choreForm_wheel.tr()
        : board.member(_performer.assigneeId ?? '')?.name ??
              board
                  .orderOf(widget.chore)
                  .map((member) => member.name)
                  .join(' → ');
    return BlocListener<SaveChoreCubit, SubmitState>(
      listenWhen: (_, state) => state.status == SubmitStatus.done,
      listener: (context, _) => Navigator.of(context).pop(),
      child: AppSheet(
        children: [
          Row(
            spacing: AppSpacing.s8,
            children: [
              ChoreIconButton(_icon, onTap: () => unawaited(_pickIcon())),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    ChoreTitleField(
                      controller: _title,
                      hint: LocaleKeys.choreForm_whatHint.tr(),
                    ),
                    PointsText(
                      author == null
                          ? LocaleKeys.choreEdit_noAuthor.tr(args: ['$_points'])
                          : LocaleKeys.choreEdit_author.tr(
                              args: [author, '$_points'],
                            ),
                      style: AppTextStyles.caption.copyWith(
                        color: c.textSecondary,
                      ),
                      coin: 14,
                    ),
                  ],
                ),
              ),
            ],
          ),
          _Row(
            LocaleKeys.choreEdit_schedule.tr(),
            ChoreText.schedule(_schedule),
            onTap: _locked ? null : () => unawaited(_pickSchedule()),
          ),
          if (board.members.length > 1)
            _Row(
              LocaleKeys.choreEdit_queue.tr(),
              order,
              onTap: () => unawaited(_pickPerformer()),
            ),
          _Row(
            LocaleKeys.choreEdit_difficulty.tr(),
            '${ChoreText.difficulty(_points)} · +$_points',
            onTap: () => unawaited(_pickPoints()),
          ),
          if (_pointsNote case final note?) _note(context, note),
          if (_locked)
            _note(
              context,
              (_swapped
                      ? LocaleKeys.swap_timeLocked
                      : LocaleKeys.fair_timeLocked)
                  .tr(),
            )
          else
            PausePicker(
              until: _pause,
              now: board.now,
              onChanged: (until) => setState(() => _pause = until),
            ),
          _note(context, LocaleKeys.choreEdit_note.tr()),
          if (state.failure case final failure?)
            Semantics(
              liveRegion: true,
              child: Text(
                failure.text,
                textAlign: TextAlign.center,
                style: AppTextStyles.label.copyWith(color: c.statusDanger),
              ),
            ),
          AppButton(
            label: LocaleKeys.common_save.tr(),
            busy: state.busy,
            onTap: _title.text.trim().isEmpty ? null : _save,
          ),
          TextButton(
            onPressed: state.busy ? null : () => unawaited(_delete()),
            style: TextButton.styleFrom(
              foregroundColor: c.statusDanger,
              textStyle: AppTextStyles.label.copyWith(fontSize: 14),
            ),
            child: Text(LocaleKeys.choreEdit_delete.tr()),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.title, this.value, {required this.onTap});

  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: onTap != null,
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 45),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.bgMuted,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            spacing: 8,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
              ),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: AppTextStyles.label
                      .weight(FontWeight.w700)
                      .copyWith(color: c.textSecondary),
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: c.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
