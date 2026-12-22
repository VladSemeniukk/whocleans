import 'package:get_it/get_it.dart';

import 'domain/usecases/spin_wheel_use_case.dart';
import 'presentation/wheel_cubit.dart';

void registerWheel(GetIt sl) {
  sl
    ..registerFactory(() => SpinWheelUseCase(sl()))
    ..registerFactoryParam<WheelCubit, String?, void>(
      (choreId, _) => WheelCubit(sl(), choreId: choreId),
    );
}
