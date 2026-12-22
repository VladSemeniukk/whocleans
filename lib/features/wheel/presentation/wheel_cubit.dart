import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../chores/domain/entities/chore.dart';
import '../domain/usecases/spin_wheel_use_case.dart';

part 'wheel_cubit.freezed.dart';

enum WheelStatus { ready, spinning, decided, failure }

@freezed
abstract class WheelState with _$WheelState {
  const factory WheelState({
    @Default(WheelStatus.ready) WheelStatus status,

    /// What to spin for. `null` for the most urgent one.
    String? choreId,

    /// Who does not take part this time.
    @Default(<String>{}) Set<String> excluded,

    /// What is or was spun for, as it was then: once decided, it is not among
    /// the chores for the wheel any more.
    Chore? chore,
    Spin? spin,
    Failure? failure,
  }) = _WheelState;
}

class WheelCubit extends Cubit<WheelState> {
  WheelCubit(this._spin, {String? choreId})
    : super(WheelState(choreId: choreId));

  final SpinWheelUseCase _spin;

  bool get _busy =>
      state.status == WheelStatus.spinning ||
      state.status == WheelStatus.decided;

  void choose({required String choreId, required Set<String> excluded}) {
    if (!_busy) emit(WheelState(choreId: choreId, excluded: excluded));
  }

  Future<void> spin({
    required String roomId,
    required Chore chore,
    required List<String> among,
    required String myId,
  }) async {
    if (_busy || among.length < 2) return;
    emit(
      state.copyWith(status: WheelStatus.spinning, chore: chore, failure: null),
    );
    final result = await _spin(
      roomId: roomId,
      chore: chore,
      among: among,
      myId: myId,
    );
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        follow(chore, value);
      case Err(:final failure):
        if (state.status != WheelStatus.spinning) return;
        emit(
          state.copyWith(
            status: WheelStatus.failure,
            chore: null,
            failure: failure,
          ),
        );
    }
  }

  /// The wheel has decided about [chore], here or on the phone of a neighbour.
  void follow(Chore chore, Spin spin) {
    if (state.status == WheelStatus.decided) return;
    emit(state.copyWith(status: WheelStatus.decided, chore: chore, spin: spin));
  }
}
