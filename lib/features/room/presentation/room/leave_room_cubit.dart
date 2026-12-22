import '../../../../core/ui/submit_cubit.dart';
import '../../domain/room_repository.dart';

class LeaveRoomCubit extends SubmitCubit {
  LeaveRoomCubit(this._rooms);

  final RoomRepository _rooms;

  Future<void> leave({required String roomId, required String userId}) =>
      submit(() => _rooms.leave(roomId: roomId, userId: userId));
}
