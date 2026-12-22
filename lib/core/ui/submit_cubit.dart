import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../result/failure.dart';
import '../result/result.dart';

part 'submit_cubit.freezed.dart';

enum SubmitStatus { idle, submitting, done, failure }

@freezed
abstract class SubmitState with _$SubmitState {
  const factory SubmitState({
    @Default(SubmitStatus.idle) SubmitStatus status,
    Failure? failure,
  }) = _SubmitState;

  const SubmitState._();

  /// Stays busy when done: the session changes next and the router leaves
  /// the screen, so a second tap must not get through.
  bool get busy =>
      status == SubmitStatus.submitting || status == SubmitStatus.done;
}

/// A screen with one button that sends something.
abstract class SubmitCubit extends Cubit<SubmitState> {
  SubmitCubit() : super(const SubmitState());

  Future<void> submit(Future<Result<void>> Function() action) async {
    if (state.busy) return;
    emit(const SubmitState(status: SubmitStatus.submitting));
    final result = await action();
    if (isClosed) return;
    emit(switch (result) {
      Ok() => const SubmitState(status: SubmitStatus.done),
      Err(:final failure) => SubmitState(
        status: SubmitStatus.failure,
        failure: failure,
      ),
    });
  }
}
