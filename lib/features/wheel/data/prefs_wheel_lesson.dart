import 'package:shared_preferences/shared_preferences.dart';

import '../domain/wheel_lesson.dart';

class PrefsWheelLesson implements WheelLesson {
  const PrefsWheelLesson(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'wheel.swiped';

  @override
  bool get learned => _prefs.getBool(_key) ?? false;

  @override
  Future<void> finish() => _prefs.setBool(_key, true);
}
