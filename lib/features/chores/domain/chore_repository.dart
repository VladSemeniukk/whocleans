import '../../../core/result/result.dart';
import 'entities/chore.dart';
import 'entities/done_chore.dart';

abstract interface class ChoreRepository {
  Stream<Result<List<Chore>>> watch(String roomId);

  /// What was done in the week from [monday], see [weekStart].
  Stream<Result<List<DoneChore>>> watchDone(String roomId, DateTime monday);

  /// [offset] is the number of the chore in the room, see [Chore.order]. In a
  /// room with neighbours its points are an offer, see [Chore.offer].
  Future<Result<void>> create({
    required String roomId,
    required ChoreDraft draft,
    required int offset,
    required String myId,
  });

  /// Saves what [Chore.edited] changed.
  Future<Result<void>> save({required String roomId, required Chore chore});

  Future<Result<void>> delete({required String roomId, required String id});

  /// Gives the points to [userId], moves the turn on and tells how many
  /// points it was. `ConflictFailure` when somebody has done it since [chore]
  /// was read: it counts once.
  Future<Result<int>> complete({
    required String roomId,
    required Chore chore,
    required String userId,
  });

  /// «Треба!»: wakes up a chore «as needed».
  Future<Result<void>> call({required String roomId, required Chore chore});

  /// Stores what the wheel decided about the chore [id] and gives what stands:
  /// the result of a neighbour if they were faster. `ConflictFailure` when the
  /// chore is no longer waiting for that deadline.
  Future<Result<Spin>> spin({
    required String roomId,
    required String id,
    required Spin spin,
  });

  /// Answers the [Chore.offer]. `ConflictFailure` when it is no longer the
  /// one in [chore].
  Future<Result<void>> answerOffer({
    required String roomId,
    required Chore chore,
    required bool agree,
  });

  Future<Result<void>> object({
    required String roomId,
    required DoneChore entry,
    required String userId,
    required String text,
  });

  Future<Result<void>> vote({
    required String roomId,
    required DoneChore entry,
    required String userId,
    required bool counts,
  });

  /// Whoever did [entry] has done it again: the neighbours look once more.
  Future<Result<void>> redo({required String roomId, required DoneChore entry});
}
