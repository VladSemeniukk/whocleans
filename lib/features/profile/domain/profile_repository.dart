import '../../../core/result/result.dart';
import 'entities/pig.dart';
import 'entities/profile.dart';

abstract interface class ProfileRepository {
  /// `Ok(null)` when the user has no profile yet.
  Stream<Result<Profile?>> watch(String userId);

  Future<Result<void>> create({
    required String userId,
    required String name,
    required Pig pig,
  });
}
