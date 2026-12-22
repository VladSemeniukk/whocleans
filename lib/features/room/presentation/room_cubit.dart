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
  RoomCubit(RoomRepository rooms, String roomId) : super(const RoomState()) {
    _subscription = rooms
        .watch(roomId)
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

  late final StreamSubscription<Result<Room>> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
