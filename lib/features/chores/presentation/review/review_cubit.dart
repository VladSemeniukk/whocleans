import '../../../../core/ui/submit_cubit.dart';
import '../../domain/chore_board.dart';
import '../../domain/chore_repository.dart';
import '../../domain/entities/chore.dart';
import '../../domain/entities/done_chore.dart';

/// One answer to a neighbour: about the points of a chore, about a swap, or
/// whether a chore is really done.
class ReviewCubit extends SubmitCubit {
  ReviewCubit(this._repository);

  final ChoreRepository _repository;

  Future<void> answerOffer({
    required String roomId,
    required Chore chore,
    required bool agree,
  }) => submit(
    () => _repository.answerOffer(roomId: roomId, chore: chore, agree: agree),
  );

  Future<void> answerSwap({
    required String roomId,
    required SwapAsk ask,
    required bool agree,
  }) => submit(
    () => _repository.answerSwap(roomId: roomId, ask: ask, agree: agree),
  );

  Future<void> object({
    required String roomId,
    required DoneChore entry,
    required String userId,
    required String text,
  }) => submit(
    () => _repository.object(
      roomId: roomId,
      entry: entry,
      userId: userId,
      text: text,
    ),
  );

  Future<void> vote({
    required String roomId,
    required DoneChore entry,
    required String userId,
    required bool counts,
  }) => submit(
    () => _repository.vote(
      roomId: roomId,
      entry: entry,
      userId: userId,
      counts: counts,
    ),
  );

  Future<void> redo({required String roomId, required DoneChore entry}) =>
      submit(() => _repository.redo(roomId: roomId, entry: entry));
}
