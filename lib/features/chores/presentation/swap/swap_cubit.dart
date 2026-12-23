import '../../../../core/ui/submit_cubit.dart';
import '../../domain/chore_repository.dart';
import '../../domain/entities/chore.dart';

/// Asks a neighbour to do a chore, or takes the question back.
class SwapCubit extends SubmitCubit {
  SwapCubit(this._repository);

  final ChoreRepository _repository;

  Future<void> ask({
    required String roomId,
    required Chore chore,
    required Swap swap,
  }) => submit(
    () => _repository.askSwap(roomId: roomId, chore: chore, swap: swap),
  );

  Future<void> cancel({required String roomId, required Chore chore}) =>
      submit(() => _repository.cancelSwap(roomId: roomId, chore: chore));
}
