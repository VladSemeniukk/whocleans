import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import 'data/room_repository_impl.dart';
import 'domain/room_repository.dart';
import 'presentation/create/create_room_cubit.dart';
import 'presentation/join/join_room_cubit.dart';
import 'presentation/room/leave_room_cubit.dart';
import 'presentation/room_cubit.dart';

void registerRoom(GetIt sl) {
  sl
    ..registerLazySingleton<RoomRepository>(
      () => RoomRepositoryImpl(FirebaseFirestore.instance),
    )
    ..registerFactoryParam<RoomCubit, String, void>(
      (roomId, _) => RoomCubit(sl(), roomId),
    )
    ..registerFactory(() => CreateRoomCubit(sl()))
    ..registerFactory(() => JoinRoomCubit(sl()))
    ..registerFactory(() => LeaveRoomCubit(sl()));
}
