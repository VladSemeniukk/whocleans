import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/result/failure.dart';
import '../../../../core/ui/failure_text.dart';
import '../../../../core/ui/submit_cubit.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/widgets/app_button.dart';
import '../../../../core/ui/widgets/app_sheet.dart';
import '../../../../core/ui/widgets/choice_pill.dart';
import '../../../../core/ui/widgets/pressable.dart';
import '../../../../core/ui/widgets/radio_dot.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../profile/presentation/widgets/pig_avatar.dart';
import '../../../room/domain/entities/room.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/chore.dart';
import '../widgets/chore_text.dart';
import 'swap_cubit.dart';

/// Figma `v2-14 Обмін`, without the acorns: who does [turn] for the user, and
/// for what. While a neighbour thinks, it offers to take the question back.
Future<void> showSwapSheet(
  BuildContext context, {
  required Turn turn,
  required ChoreBoard board,
  required String roomId,
  required SwapCubit Function() newCubit,
}) => showAppSheet<void>(
  context,
  builder: (_) => BlocProvider(
    create: (_) => newCubit(),
    child: BlocListener<SwapCubit, SubmitState>(
      listenWhen: (_, state) => state.status == SubmitStatus.done,
      listener: (context, _) => Navigator.of(context).pop(),
      child: switch (board.asked(turn.chore)) {
        null => _AskSheet(turn: turn, board: board, roomId: roomId),
        final member => _WaitSheet(turn: turn, member: member, roomId: roomId),
      },
    ),
  ),
);

class _AskSheet extends StatefulWidget {
  const _AskSheet({
    required this.turn,
    required this.board,
    required this.roomId,
  });

  final Turn turn;
  final ChoreBoard board;
  final String roomId;

  @override
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  Turn get _turn => widget.turn;
  ChoreBoard get _board => widget.board;

  late final _others = [
    for (final member in _board.members)
      if (member.id != _board.myId) member,
  ];

  /// First who has the least to do on that day.
  late Member _to = _others.reduce(
    (a, b) => _board.busyOn(_turn.due, b) < _board.busyOn(_turn.due, a) ? b : a,
  );
  late Turn? _inReturn = _returns.firstOrNull;

  List<Turn> get _returns => _board.returnsOf(_to, chore: _turn.chore);

  void _ask() {
    final chore = _turn.chore;
    unawaited(
      context.read<SwapCubit>().ask(
        roomId: widget.roomId,
        chore: chore,
        swap: Swap(
          dueAt: chore.dueAt!,
          from: _board.myId,
          to: _to.id,
          inReturn: switch (_inReturn?.chore) {
            null => null,
            final other => SwapReturn(choreId: other.id, dueAt: other.dueAt!),
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final now = _board.now;
    final day = ChoreText.capital(ChoreText.near(_turn.due, now));
    return AppSheet(
      children: [
        Text(LocaleKeys.swap_who.tr(), style: AppTextStyles.title),
        Text(
          '${_turn.chore.title} · ${ChoreText.near(_turn.due, now)}'
          ' · ${ChoreText.due(_turn, now)}',
          style: AppTextStyles.label.copyWith(color: c.textSecondary),
        ),
        Column(
          spacing: AppSpacing.s8,
          children: [
            for (final member in _others)
              _MemberRow(
                member,
                details: member == _board.refused(_turn.chore)
                    ? LocaleKeys.swap_refusedBy.tr()
                    : switch (_board.busyOn(_turn.due, member)) {
                        0 => '$day · ${LocaleKeys.swap_free.tr()}',
                        final count =>
                          '$day · ${LocaleKeys.swap_busy.plural(count)}',
                      },
                selected: member == _to,
                onTap: () => setState(() {
                  _to = member;
                  _inReturn = _returns.firstOrNull;
                }),
              ),
          ],
        ),
        Text(
          LocaleKeys.swap_inReturn.tr(),
          style: AppTextStyles.bodyStrong.copyWith(fontSize: 14),
        ),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final turn in _returns)
              ChoicePill(
                label:
                    '${turn.chore.title}'
                    ' · ${ChoreText.near(turn.due, now)}',
                selected: turn.chore.id == _inReturn?.chore.id,
                onTap: () => setState(() => _inReturn = turn),
              ),
            ChoicePill(
              label: LocaleKeys.swap_owe.tr(),
              selected: _inReturn == null,
              onTap: () => setState(() => _inReturn = null),
            ),
          ],
        ),
        Text(
          (_inReturn != null
                  ? LocaleKeys.swap_returnNote
                  : _board.comesBack(_turn.chore)
                  ? LocaleKeys.swap_oweNote
                  : LocaleKeys.swap_favourNote)
              .tr(),
          style: AppTextStyles.caption.copyWith(color: c.textSecondary),
        ),
        const _Failure(),
        AppButton(
          label: LocaleKeys.swap_ask.tr(args: [_to.name]),
          kind: AppButtonKind.orange,
          busy: context.watch<SwapCubit>().state.busy,
          onTap: _ask,
        ),
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow(
    this.member, {
    required this.details,
    required this.selected,
    required this.onTap,
  });

  final Member member;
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
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
          decoration: BoxDecoration(
            color: selected ? c.bgHighlight : c.bgSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? c.accentOrange : c.borderDefault,
              width: 2,
            ),
          ),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              PigAvatar(member.pig, size: 38),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: AppTextStyles.bodyStrong),
                    Text(
                      details,
                      style: AppTextStyles.caption.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              RadioDot(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaitSheet extends StatelessWidget {
  const _WaitSheet({
    required this.turn,
    required this.member,
    required this.roomId,
  });

  final Turn turn;
  final Member member;
  final String roomId;

  @override
  Widget build(BuildContext context) => AppSheet(
    children: [
      Center(child: PigAvatar(member.pig, size: 72)),
      Text(
        LocaleKeys.swap_waitTitle.tr(args: [member.name]),
        textAlign: TextAlign.center,
        style: AppTextStyles.title,
      ),
      Text(
        LocaleKeys.swap_waitDetails.tr(args: [turn.chore.title]),
        textAlign: TextAlign.center,
        style: AppTextStyles.body.copyWith(color: context.colors.textSecondary),
      ),
      const _Failure(),
      AppButton(
        label: LocaleKeys.swap_wait.tr(),
        onTap: () => Navigator.of(context).pop(),
      ),
      AppButton(
        label: LocaleKeys.swap_cancel.tr(),
        kind: AppButtonKind.outlined,
        busy: context.watch<SwapCubit>().state.busy,
        onTap: () => unawaited(
          context.read<SwapCubit>().cancel(roomId: roomId, chore: turn.chore),
        ),
      ),
    ],
  );
}

class _Failure extends StatelessWidget {
  const _Failure();

  @override
  Widget build(BuildContext context) => switch (context
      .watch<SwapCubit>()
      .state
      .failure) {
    null => const SizedBox.shrink(),
    final failure => Semantics(
      liveRegion: true,
      child: Text(
        failure is ConflictFailure
            ? LocaleKeys.fair_changed.tr()
            : failure.text,
        textAlign: TextAlign.center,
        style: AppTextStyles.label.copyWith(color: context.colors.statusDanger),
      ),
    ),
  };
}
