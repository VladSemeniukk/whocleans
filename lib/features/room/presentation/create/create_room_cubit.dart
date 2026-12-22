import '../../../../core/ui/submit_cubit.dart';
import '../../../chores/domain/entities/chore.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/room_repository.dart';

class CreateRoomCubit extends SubmitCubit {
  CreateRoomCubit(this._rooms);

  final RoomRepository _rooms;

  Future<void> create({
    required String name,
    required Profile me,
    required List<ChoreDraft> chores,
  }) => submit(() => _rooms.create(name: name.trim(), me: me, chores: chores));
}
