import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service locator. Use it only here, in feature modules and in
/// `BlocProvider(create: ...)`; classes get dependencies via constructors.
final sl = GetIt.instance;

/// Collects the modules of all features: `registerChores(sl)` and so on.
void setupDi({required SharedPreferences prefs}) {
  sl.registerSingleton<SharedPreferences>(prefs);
}
