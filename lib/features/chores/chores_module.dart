import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import 'data/chore_repository_impl.dart';
import 'domain/chore_repository.dart';
import 'presentation/chore_action_cubit.dart';
import 'presentation/chores_cubit.dart';
import 'presentation/review/review_cubit.dart';
import 'presentation/save_chore_cubit.dart';
import 'presentation/swap/swap_cubit.dart';

void registerChores(GetIt sl) {
  sl
    ..registerLazySingleton<ChoreRepository>(
      () => ChoreRepositoryImpl(FirebaseFirestore.instance),
    )
    ..registerFactoryParam<ChoresCubit, String, void>(
      (roomId, _) => ChoresCubit(sl(), roomId),
    )
    ..registerFactory(() => ChoreActionCubit(sl()))
    ..registerFactory(() => SaveChoreCubit(sl()))
    ..registerFactory(() => ReviewCubit(sl()))
    ..registerFactory(() => SwapCubit(sl()));
}
