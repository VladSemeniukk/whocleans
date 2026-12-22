import 'dart:math';

import '../../../../core/result/result.dart';
import '../../../chores/domain/chore_repository.dart';
import '../../../chores/domain/entities/chore.dart';

/// Picks who gets the chore this time, everyone with the same chance, and
/// stores it. The wheel on the screen only shows the result.
class SpinWheelUseCase {
  SpinWheelUseCase(this._repository, [Random? random])
    : _random = random ?? Random.secure();

  final ChoreRepository _repository;
  final Random _random;

  /// Gives what stands for everybody: maybe the result of a neighbour who was
  /// faster.
  Future<Result<Spin>> call({
    required String roomId,
    required Chore chore,
    required List<String> among,
    required String myId,
  }) => _repository.spin(
    roomId: roomId,
    id: chore.id,
    spin: Spin(
      dueAt: chore.dueAt!,
      among: among,
      winner: among[_random.nextInt(among.length)],
      by: myId,
    ),
  );
}
