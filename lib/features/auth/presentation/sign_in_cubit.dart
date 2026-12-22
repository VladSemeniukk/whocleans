import '../../../core/result/result.dart';
import '../../../core/ui/submit_cubit.dart';
import '../domain/auth_repository.dart';

class SignInCubit extends SubmitCubit {
  SignInCubit(this._auth);

  final AuthRepository _auth;

  Future<void> signIn() async {
    var closed = false;
    await submit(() async {
      final result = await _auth.signInWithGoogle();
      closed = result == const Ok(false);
      return result;
    });
    // The user changed their mind: nothing to report.
    if (closed && !isClosed) emit(const SubmitState());
  }
}
