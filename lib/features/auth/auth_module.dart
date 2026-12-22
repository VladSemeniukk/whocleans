import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../core/firebase/emulator.dart';
import '../../firebase_options.dart';
import 'data/auth_repository_impl.dart';
import 'data/google_id_token.dart';
import 'domain/auth_repository.dart';
import 'presentation/sign_in_cubit.dart';

void registerAuth(GetIt sl) {
  sl
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        FirebaseAuth.instance,
        useEmulator
            ? const EmulatorGoogleIdToken()
            : RealGoogleIdToken(
                iosClientId: DefaultFirebaseOptions.currentPlatform.iosClientId,
              ),
      ),
    )
    ..registerFactory(() => SignInCubit(sl()));
}
