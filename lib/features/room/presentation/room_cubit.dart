import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/entities/room.dart';
import '../domain/room_repository.dart';

part 'room_cubit.freezed.dart';

enum RoomStatus { loading, loaded, failure }

@freezed
abstract class RoomState with _$RoomState {
  const factory RoomState({
    @Default(RoomStatus.loading) RoomStatus status,
    Room? room,
    Failure? failure,
  }) = _RoomState;
}

/// The room of the user, live: a neighbour who joins shows up at once.
class RoomCubit extends Cubit<RoomState> {
  RoomCubit(this._rooms, this._roomId) : super(const RoomState()) {
    _watch();
  }

  final RoomRepository _rooms;
  final String _roomId;

  StreamSubscription<Result<Room>>? _subscription;

  void _watch() {
    _subscription = _rooms
        .watch(_roomId)
        .listen(
          (result) => emit(switch (result) {
            Ok(:final value) => RoomState(
              status: RoomStatus.loaded,
              room: value,
            ),
            Err(:final failure) => RoomState(
              status: RoomStatus.failure,
              failure: failure,
            ),
          }),
        );
  }

  /// After a failure: Firestore ends a live query on an error.
  void retry() {
    if (state.status != RoomStatus.failure) return;
    unawaited(_subscription?.cancel());
    emit(const RoomState());
    _watch();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
