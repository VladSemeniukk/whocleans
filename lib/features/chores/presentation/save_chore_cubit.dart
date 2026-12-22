import '../../../core/ui/submit_cubit.dart';
import '../domain/chore_repository.dart';
import '../domain/entities/chore.dart';

/// The form of a new chore and the sheet that changes one.
class SaveChoreCubit extends SubmitCubit {
  SaveChoreCubit(this._repository);

  final ChoreRepository _repository;

  /// [offset]: how many chores the room has.
  Future<void> create({
    required String roomId,
    required ChoreDraft draft,
    required int offset,
    required String myId,
  }) => submit(
    () => _repository.create(
      roomId: roomId,
      draft: draft,
      offset: offset,
      myId: myId,
    ),
  );

  Future<void> save({required String roomId, required Chore chore}) =>
      submit(() => _repository.save(roomId: roomId, chore: chore));

  Future<void> delete({required String roomId, required String id}) =>
      submit(() => _repository.delete(roomId: roomId, id: id));
}
