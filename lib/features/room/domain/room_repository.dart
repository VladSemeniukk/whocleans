import '../../../core/result/result.dart';
import '../../chores/domain/entities/chore.dart';
import '../../profile/domain/entities/profile.dart';
import 'entities/room.dart';
import 'entities/room_code.dart';

abstract interface class RoomRepository {
  Stream<Result<Room>> watch(String roomId);

  /// `NotFoundFailure` for a wrong code.
  Future<Result<Room>> findByCode(RoomCode code);

  /// Each of these also changes the room in the user's profile.
  Future<Result<void>> create({
    required String name,
    required Profile me,
    required List<ChoreDraft> chores,
  });

  Future<Result<void>> join({required String roomId, required Profile me});

  /// The last one out deletes the room with its chores. The chores of the one
  /// who leaves a room with others go on by themselves, see [Chore.order].
  Future<Result<void>> leave({required String roomId, required String userId});
}
