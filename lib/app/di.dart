import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/auth_module.dart';
import '../features/chores/chores_module.dart';
import '../features/onboarding/onboarding_module.dart';
import '../features/profile/profile_module.dart';
import '../features/room/room_module.dart';
import '../features/session/presentation/session_cubit.dart';
import '../features/wheel/wheel_module.dart';

/// Service locator. Use it only here, in feature modules and in
/// `BlocProvider(create: ...)`; classes get dependencies via constructors.
final sl = GetIt.instance;

/// Collects the modules of all features.
void setupDi({required SharedPreferences prefs}) {
  sl.registerSingleton<SharedPreferences>(prefs);
  registerOnboarding(sl);
  registerAuth(sl);
  registerProfile(sl);
  registerRoom(sl);
  registerChores(sl);
  registerWheel(sl);
  sl.registerLazySingleton(() => SessionCubit(sl(), sl()));
}
