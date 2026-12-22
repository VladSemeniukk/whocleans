import '../../../core/ui/submit_cubit.dart';
import '../domain/entities/pig.dart';
import '../domain/profile_repository.dart';

class ProfileSetupCubit extends SubmitCubit {
  ProfileSetupCubit(this._profiles);

  final ProfileRepository _profiles;

  Future<void> save({
    required String userId,
    required String name,
    required Pig pig,
  }) => submit(
    () => _profiles.create(userId: userId, name: name.trim(), pig: pig),
  );
}
