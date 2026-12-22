import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import 'data/profile_repository_impl.dart';
import 'domain/profile_repository.dart';
import 'presentation/profile_setup_cubit.dart';

void registerProfile(GetIt sl) {
  sl
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(FirebaseFirestore.instance),
    )
    ..registerFactory(() => ProfileSetupCubit(sl()));
}
