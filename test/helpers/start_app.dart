import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whocleans/app/app.dart';
import 'package:whocleans/app/di.dart';
import 'package:whocleans/app/router/app_router.dart';
import 'package:whocleans/features/auth/domain/auth_repository.dart';
import 'package:whocleans/features/chores/domain/chore_repository.dart';
import 'package:whocleans/features/chores/presentation/chores_cubit.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/profile/domain/entities/profile.dart';
import 'package:whocleans/features/profile/domain/profile_repository.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';
import 'package:whocleans/features/room/domain/entities/room_code.dart';
import 'package:whocleans/features/room/domain/room_repository.dart';
import 'package:whocleans/features/session/presentation/session_cubit.dart';

import 'fakes.dart';
import 'localized.dart';

const vlad = Profile(id: 'vlad', name: 'Влад', pig: Pig.plain, roomId: 'r1');
const nazar = Profile(id: 'nazar', name: 'Назар', pig: Pig.cleaner);
const oleh = Profile(id: 'oleh', name: 'Олег', pig: Pig.sleepy);

Room roomOf(List<Profile> members) => Room(
  id: 'r1',
  name: 'Кімната 214',
  code: RoomCode.tryParse('A7K29Q')!,
  ownerId: members.first.id,
  members: [for (final member in members) memberOf(member)],
);

/// The app over [backend]. By default on the smallest phone with the largest
/// text of iOS: an overflow fails the test.
Future<GoRouter> startApp(
  WidgetTester tester,
  FakeBackend backend, {
  String language = 'uk',
  Size size = const Size(360, 640),
  double textScale = 3,
  FakeViewPadding padding = FakeViewPadding.zero,
  DateTime Function() clock = DateTime.now,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = padding
    ..viewPadding = padding;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  await sl.reset();
  setupDi(prefs: await SharedPreferences.getInstance());
  sl
    ..allowReassignment = true
    ..registerSingleton<AuthRepository>(backend.auth)
    ..registerSingleton<ProfileRepository>(backend.profiles)
    ..registerSingleton<RoomRepository>(backend.roomRepository)
    ..registerSingleton<ChoreRepository>(backend.choreRepository)
    ..registerFactoryParam<ChoresCubit, String, void>(
      (roomId, _) => ChoresCubit(sl(), roomId, clock: clock),
    );
  final session = sl<SessionCubit>();
  addTearDown(session.close);
  final router = createRouter(session);
  await pumpAndLoadTranslations(
    tester,
    App(router: router, session: session, phoneLanguages: [Locale(language)]),
  );
  await tester.pumpAndSettle();
  return router;
}

/// Lists build only what is near the screen.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  final list = find.byType(Scrollable).hitTestable().first;
  await tester.drag(list, const Offset(0, 5000));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(finder, 150, scrollable: list);
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
