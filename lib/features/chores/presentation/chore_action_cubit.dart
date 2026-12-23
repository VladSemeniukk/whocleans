import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/chore_repository.dart';
import '../domain/entities/chore.dart';

part 'chore_action_cubit.freezed.dart';

enum ChoreActionStatus { idle, running, completed, called, failure }

@freezed
abstract class ChoreActionState with _$ChoreActionState {
  const factory ChoreActionState({
    @Default(ChoreActionStatus.idle) ChoreActionStatus status,

    /// What the action is or was about.
    Chore? chore,

    /// What it gave, once completed.
    @Default(0) int points,
    Failure? failure,
  }) = _ChoreActionState;

  const ChoreActionState._();

  bool isRunning(Chore chore) =>
      status == ChoreActionStatus.running && this.chore?.id == chore.id;
}

/// «Зроблено» and «Треба!» in a list of chores. One at a time.
class ChoreActionCubit extends Cubit<ChoreActionState> {
  ChoreActionCubit(this._repository) : super(const ChoreActionState());

  final ChoreRepository _repository;

  Future<void> complete({
    required String roomId,
    required Chore chore,
    required String userId,
  }) => _run(
    chore,
    () => _repository.complete(roomId: roomId, chore: chore, userId: userId),
    ChoreActionStatus.completed,
  );

  Future<void> call({required String roomId, required Chore chore}) => _run(
    chore,
    () => _repository.call(roomId: roomId, chore: chore),
    ChoreActionStatus.called,
  );

  Future<void> _run(
    Chore chore,
    Future<Result<Object?>> Function() action,
    ChoreActionStatus done,
  ) async {
    if (isClosed || state.status == ChoreActionStatus.running) return;
    emit(ChoreActionState(status: ChoreActionStatus.running, chore: chore));
    final result = await action();
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => ChoreActionState(
        status: done,
        chore: chore,
        points: value is int ? value : 0,
      ),
      Err(:final failure) => ChoreActionState(
        status: ChoreActionStatus.failure,
        chore: chore,
        failure: failure,
      ),
    });
  }
}
