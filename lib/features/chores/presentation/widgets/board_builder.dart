import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/result/failure.dart';
import '../../../../core/ui/failure_text.dart';
import '../../../../core/ui/theme/app_dimens.dart';
import '../../../../core/ui/widgets/failure_view.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../../room/domain/entities/room.dart';
import '../../../room/presentation/room_cubit.dart';
import '../../domain/chore_board.dart';
import '../../domain/entities/chore.dart';
import '../../domain/entities/done_chore.dart';
import '../chore_action_cubit.dart';
import '../chores_cubit.dart';

/// The room and its chores, once both are here. What is already here stays
/// on screen when the connection fails.
class BoardBuilder extends StatelessWidget {
  const BoardBuilder({
    super.key,
    required this.myId,
    required this.loading,
    required this.builder,
    this.fullPage = false,
    this.onBack,
  });

  final String myId;
  final Widget loading;
  final Widget Function(BuildContext context, Room room, ChoreBoard board)
  builder;

  /// It fills the page, so a failure does too.
  final bool fullPage;

  /// On the page of a failure.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final RoomState(:room, failure: roomFailure) = context
        .watch<RoomCubit>()
        .state;
    final ChoresState(:chores, :done, :now, :failure) = context
        .watch<ChoresCubit>()
        .state;
    if (room != null && chores != null && done != null) {
      return builder(
        context,
        room,
        ChoreBoard(
          members: room.members,
          myId: myId,
          chores: chores,
          done: done,
          now: now,
        ),
      );
    }
    void retry() {
      context.read<RoomCubit>().retry();
      context.read<ChoresCubit>().retry();
    }

    return switch (roomFailure ?? failure) {
      null => loading,
      final failure when fullPage => FailurePage(
        failure,
        onRetry: retry,
        onBack: onBack,
      ),
      final failure => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s16),
        child: FailureView(failure, onRetry: retry),
      ),
    };
  }
}

/// What the page after «Зроблено» tells: the points, when they count, and
/// whether there are none because no neighbour agreed to them.
typedef Completion = ({int points, DateTime? countsAt, bool unpaid});

/// Answers to what [ChoreActionCubit] did, on any screen with chores.
class ChoreActionListener extends StatelessWidget {
  const ChoreActionListener({
    super.key,
    required this.onCompleted,
    required this.child,
  });

  final void Function(Completion completion) onCompleted;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<ChoreActionCubit, ChoreActionState>(
        listener: (context, state) {
          final ChoreActionState(:status, :chore, :points, :failure) = state;
          if (status == ChoreActionStatus.completed) {
            final alone =
                context.read<RoomCubit>().state.room?.members.length == 1;
            onCompleted((
              points: points,
              countsAt: alone ? null : DateTime.now().add(DoneChore.window),
              unpaid: points == 0 && chore!.isUnpaid,
            ));
          }
          final text = switch (failure) {
            // Somebody was faster.
            ConflictFailure() => LocaleKeys.chores_alreadyDone.tr(),
            final failure? => failure.text,
            null when status == ChoreActionStatus.called => _calledText(
              chore!,
              context.read<RoomCubit>().state.room?.members ?? const [],
            ),
            null => null,
          };
          if (text == null) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(text)));
        },
        child: child,
      );

  static String? _calledText(Chore chore, List<Member> members) {
    if (members.isEmpty) return null;
    final turn = chore.turn([for (final member in members) member.id]);
    if (turn == null) {
      return LocaleKeys.chores_calledWheel.tr(args: [chore.title]);
    }
    return LocaleKeys.chores_called.tr(
      args: [
        chore.title,
        members.firstWhere((member) => member.id == turn).name,
      ],
    );
  }
}
