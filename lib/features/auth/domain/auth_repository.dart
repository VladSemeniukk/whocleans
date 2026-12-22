import '../../../core/result/result.dart';
import 'entities/auth_user.dart';

abstract interface class AuthRepository {
  /// The current user at once, then every sign-in and sign-out.
  Stream<AuthUser?> watchUser();

  /// `false` when the user closed the Google window.
  Future<Result<bool>> signInWithGoogle();

  Future<Result<void>> signOut();
}
