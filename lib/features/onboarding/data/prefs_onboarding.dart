import 'package:shared_preferences/shared_preferences.dart';

import '../domain/onboarding.dart';

class PrefsOnboarding implements Onboarding {
  const PrefsOnboarding(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'onboarding.seen';

  @override
  bool get seen => _prefs.getBool(_key) ?? false;

  @override
  Future<void> finish() => _prefs.setBool(_key, true);
}
