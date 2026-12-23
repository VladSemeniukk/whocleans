import 'package:get_it/get_it.dart';

import 'data/prefs_onboarding.dart';
import 'domain/onboarding.dart';

void registerOnboarding(GetIt sl) =>
    sl.registerLazySingleton<Onboarding>(() => PrefsOnboarding(sl()));
