import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/firebase/firebase_call.dart';
import '../../../core/result/result.dart';
import '../domain/auth_repository.dart';
import '../domain/entities/auth_user.dart';
import 'google_id_token.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._auth, this._google);

  final FirebaseAuth _auth;
  final GoogleIdToken _google;

  @override
  Stream<AuthUser?> watchUser() => _auth.authStateChanges().map(
    (user) => user == null
        ? null
        : AuthUser(id: user.uid, displayName: user.displayName),
  );

  @override
  Future<Result<bool>> signInWithGoogle() => firebaseCall(() async {
    final idToken = await _google.request();
    if (idToken == null) return false;
    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    return true;
  });

  @override
  Future<Result<void>> signOut() => firebaseCall(() async {
    await _auth.signOut();
    // The next sign-in asks for an account again.
    await _google.forget();
  });
}
