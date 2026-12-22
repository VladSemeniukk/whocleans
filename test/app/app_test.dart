import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whocleans/app/app.dart';
import 'package:whocleans/app/di.dart';
import 'package:whocleans/app/router/app_router.dart';
import 'package:whocleans/app/router/main_tab_bar.dart';
import 'package:whocleans/core/ui/widgets/confirm_sheet.dart';
import 'package:whocleans/features/auth/domain/auth_repository.dart';
import 'package:whocleans/features/auth/domain/entities/auth_user.dart';
import 'package:whocleans/features/chores/domain/chore_repository.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/profile/domain/entities/profile.dart';
import 'package:whocleans/features/profile/domain/profile_repository.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';
import 'package:whocleans/features/room/domain/entities/room_code.dart';
import 'package:whocleans/features/room/domain/room_repository.dart';
import 'package:whocleans/features/session/presentation/session_cubit.dart';

import '../helpers/fakes.dart';
import '../helpers/fonts.dart';
import '../helpers/localized.dart';

const _me = Profile(id: 'vlad', name: 'Влад', pig: Pig.plain, roomId: 'r1');
const _nazar = Profile(id: 'nazar', name: 'Назар', pig: Pig.cleaner);

Room _room(List<Profile> members) => Room(
  id: 'r1',
  name: 'Кімната 214',
  code: RoomCode.tryParse('A7K29Q')!,
  ownerId: members.first.id,
  members: [for (final member in members) memberOf(member)],
);

/// The app over [backend], on the smallest phone with the largest text of
/// iOS: an overflow fails the test.
Future<void> _start(
  WidgetTester tester,
  FakeBackend backend, {
  String language = 'uk',
}) async {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 3;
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
    ..registerSingleton<ChoreRepository>(backend.choreRepository);
  final session = sl<SessionCubit>();
  addTearDown(session.close);
  await pumpAndLoadTranslations(
    tester,
    App(
      router: createRouter(session),
      session: session,
      phoneLanguages: [Locale(language)],
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  for (final (language, tabs, wheel) in [
    ('uk', ['Рейтинг', 'Справи'], 'Колесо'),
    ('en', ['Rating', 'Chores'], 'The wheel'),
  ]) {
    testWidgets('opens every tab and the wheel ($language)', (tester) async {
      await _start(
        tester,
        FakeBackend(
          user: const AuthUser(id: 'vlad'),
          profile: _me,
          room: _room([_me]),
        ),
        language: language,
      );
      expect(find.text('Кімната 214'), findsOneWidget);

      for (final tab in tabs) {
        await tester.tap(
          find.descendant(
            of: find.byType(MainTabBar),
            matching: find.text(tab),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.widgetWithText(AppBar, tab), findsOneWidget);
      }

      await tester.tap(find.bySemanticsLabel(wheel));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, wheel), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(MainTabBar), findsOneWidget);
    });
  }

  testWidgets('a new user signs in and creates a room', (tester) async {
    final backend = FakeBackend();
    await _start(tester, backend);

    await _tap(tester, find.text('Продовжити з Google'));
    // The first name from Google is already there.
    expect(find.text('Влад'), findsOneWidget);
    await _tap(tester, find.bySemanticsLabel('Свинка 2'));
    await _tap(tester, find.text('Далі'));
    expect(backend.profile?.pig, Pig.bandana);

    await _tap(tester, find.text('Створити кімнату'));
    await tester.enterText(find.byType(TextField), ' Кімната 214 ');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Створити кімнату'));

    expect(find.text('Кімната 214: усе готово!'), findsOneWidget);
    await _tap(tester, find.text('Пізніше'));
    expect(find.byType(MainTabBar), findsOneWidget);
    expect(find.text('Кімната 214'), findsOneWidget);
  });

  testWidgets('an invited user joins by the code, then leaves', (tester) async {
    await _start(
      tester,
      FakeBackend(
        user: const AuthUser(id: 'vlad'),
        profile: const Profile(id: 'vlad', name: 'Влад', pig: Pig.plain),
        room: _room([_nazar]),
      ),
    );

    await _tap(tester, find.text('Приєднатися'));
    await tester.enterText(find.byType(TextField), 'zzz-zzz');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Знайти кімнату'));
    expect(find.text('Кімнату не знайдено'), findsOneWidget);

    // Pasted from a message, in small letters.
    await tester.enterText(find.byType(TextField), 'a7k-29q');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Знайти кімнату'));
    expect(find.text('Назар'), findsOneWidget);
    await _tap(tester, find.text('Заходжу в кімнату'));

    expect(find.text('Хрю! Ласкаво просимо'), findsOneWidget);
    await _tap(tester, find.text('Погнали!'));
    await _tap(tester, find.bySemanticsLabel('Сусіди · 2'));
    await tester.scrollUntilVisible(find.text('Влад (ти)'), 200);

    await tester.scrollUntilVisible(find.text('Вийти з кімнати'), 200);
    await _tap(tester, find.text('Вийти з кімнати'));
    await _tap(
      tester,
      find.descendant(
        of: find.byType(ConfirmSheet),
        matching: find.text('Вийти з кімнати'),
      ),
    );
    expect(find.text('Хрю! Що робимо?'), findsOneWidget);
  });
}
