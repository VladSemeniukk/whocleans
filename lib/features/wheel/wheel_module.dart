import 'package:get_it/get_it.dart';

import 'data/prefs_wheel_lesson.dart';
import 'domain/usecases/spin_wheel_use_case.dart';
import 'domain/wheel_lesson.dart';
import 'presentation/wheel_cubit.dart';

void registerWheel(GetIt sl) {
  sl
    ..registerFactory(() => SpinWheelUseCase(sl()))
    ..registerLazySingleton<WheelLesson>(() => PrefsWheelLesson(sl()))
    ..registerFactoryParam<WheelCubit, String?, void>(
      (choreId, _) => WheelCubit(sl(), sl(), choreId: choreId),
    );
}
