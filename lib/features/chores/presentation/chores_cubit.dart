import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/chore_repository.dart';
import '../domain/entities/chore.dart';
import '../domain/entities/done_chore.dart';

part 'chores_cubit.freezed.dart';

enum ChoresStatus { loading, loaded, failure }

@freezed
abstract class ChoresState with _$ChoresState {
  const factory ChoresState({
    @Default(ChoresStatus.loading) ChoresStatus status,

    /// `null` until they come.
    List<Chore>? chores,

    /// Done this week.
    List<DoneChore>? done,

    /// Local. What is late and what is today depends on it.
    required DateTime now,
    Failure? failure,
  }) = _ChoresState;
}

/// The chores of the room and what was done this week, live. Moves with the
/// clock too: a chore gets late, a new day and a new week come.
class ChoresCubit extends Cubit<ChoresState> {
  ChoresCubit(this._repository, this._roomId, {this._clock = DateTime.now})
    : super(ChoresState(now: _clock())) {
    _watchChores();
    _watchDone();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
  }

  final ChoreRepository _repository;
  final String _roomId;
  final DateTime Function() _clock;

  StreamSubscription<Result<List<Chore>>>? _choresSubscription;
  late final Timer _timer;
  StreamSubscription<Result<List<DoneChore>>>? _doneSubscription;

  void _watchChores() {
    unawaited(_choresSubscription?.cancel());
    _choresSubscription = _repository
        .watch(_roomId)
        .listen(
          (result) => _emit(switch (result) {
            Ok(:final value) => state.copyWith(chores: value, failure: null),
            Err(:final failure) => state.copyWith(failure: failure),
          }),
        );
  }

  /// After a failure: Firestore ends a live query on an error.
  void retry() {
    if (state.failure == null) return;
    _emit(state.copyWith(failure: null));
    _watchChores();
    _watchDone();
  }

  void _watchDone() {
    unawaited(_doneSubscription?.cancel());
    _doneSubscription = _repository
        .watchDone(_roomId, weekStart(state.now))
        .listen(
          (result) => _emit(switch (result) {
            Ok(:final value) => state.copyWith(done: value, failure: null),
            Err(:final failure) => state.copyWith(failure: failure),
          }),
        );
  }

  void _tick() {
    final before = weekStart(state.now);
    _emit(state.copyWith(now: _clock()));
    if (weekStart(state.now) != before) {
      _emit(state.copyWith(done: const []));
      _watchDone();
    }
  }

  void _emit(ChoresState next) => emit(
    next.copyWith(
      now: _clock(),
      status: next.failure != null
          ? ChoresStatus.failure
          : next.chores == null || next.done == null
          ? ChoresStatus.loading
          : ChoresStatus.loaded,
    ),
  );

  @override
  Future<void> close() async {
    _timer.cancel();
    await _choresSubscription?.cancel();
    await _doneSubscription?.cancel();
    return super.close();
  }
}
