import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/result/failure.dart';
import '../../../../core/result/result.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/room.dart';
import '../../domain/entities/room_code.dart';
import '../../domain/room_repository.dart';

part 'join_room_cubit.freezed.dart';

enum JoinRoomStatus { entering, searching, notFound, found, joining, joined }

@freezed
abstract class JoinRoomState with _$JoinRoomState {
  const factory JoinRoomState({
    @Default(JoinRoomStatus.entering) JoinRoomStatus status,

    /// The room behind the code, from [JoinRoomStatus.found] on.
    Room? room,

    /// The last request failed for another reason than a wrong code.
    Failure? failure,
  }) = _JoinRoomState;
}

/// The code, then the room behind it, then joining.
class JoinRoomCubit extends Cubit<JoinRoomState> {
  JoinRoomCubit(this._rooms) : super(const JoinRoomState());

  final RoomRepository _rooms;

  Future<void> find(RoomCode code) async {
    if (state.status == JoinRoomStatus.searching) return;
    emit(const JoinRoomState(status: JoinRoomStatus.searching));
    final result = await _rooms.findByCode(code);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => JoinRoomState(
        status: JoinRoomStatus.found,
        room: value,
      ),
      Err(failure: NotFoundFailure()) => const JoinRoomState(
        status: JoinRoomStatus.notFound,
      ),
      Err(:final failure) => JoinRoomState(failure: failure),
    });
  }

  /// Another code: the user edits it, or it is not their room.
  void enterAgain() => emit(const JoinRoomState());

  Future<void> join(Profile me) async {
    final room = state.room;
    if (state.status != JoinRoomStatus.found || room == null) return;
    emit(JoinRoomState(status: JoinRoomStatus.joining, room: room));
    final result = await _rooms.join(roomId: room.id, me: me);
    if (isClosed) return;
    emit(switch (result) {
      Ok() => JoinRoomState(status: JoinRoomStatus.joined, room: room),
      Err(:final failure) => JoinRoomState(
        status: JoinRoomStatus.found,
        room: room,
        failure: failure,
      ),
    });
  }
}
