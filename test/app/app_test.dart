import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whocleans/app/app.dart';
import 'package:whocleans/app/di.dart';
import 'package:whocleans/app/router/app_router.dart';
import 'package:whocleans/app/router/main_tab_bar.dart';
import 'package:whocleans/core/ui/widgets/confirm_sheet.dart';
import 'package:whocleans/core/ui/widgets/round_back_button.dart';
import 'package:whocleans/features/auth/domain/auth_repository.dart';
import 'package:whocleans/features/auth/domain/entities/auth_user.dart';
import 'package:whocleans/features/chores/domain/chore_repository.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/profile/domain/entities/profile.dart';
import 'package:whocleans/features/profile/domain/profile_repository.dart';
import 'package:whocleans/features/room/domain/entities/room.dart';
import 'package:whocleans/features/room/domain/entities/room_code.dart';
import 'package:whocleans/features/room/domain/room_repository.dart';
import 'package:whocleans/features/session/presentation/session_cubit.dart';
import 'package:whocleans/features/wheel/presentation/widgets/wheel_locked_card.dart';

import '../helpers/fakes.dart';
import '../helpers/fonts.dart';
import '../helpers/localized.dart';

const _me = Profile(id: 'vlad', name: 'Влад', pig: Pig.plain, roomId: 'r1');
const _nazar = Profile(id: 'nazar', name: 'Назар', pig: Pig.cleaner);
const _oleh = Profile(id: 'oleh', name: 'Олег', pig: Pig.sleepy);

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

/// Lists build only what is near the screen.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  final list = find.byType(Scrollable).hitTestable().first;
  await tester.drag(list, const Offset(0, 5000));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(finder, 150, scrollable: list);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _scrollTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  for (final (language, tabs, wheel) in [
    ('uk', {'Рейтинг': 'ЧЕМПІОНИ ТИЖНЯ', 'Справи': 'Тиждень'}, 'Колесо'),
    ('en', {'Rating': 'CHAMPIONS OF THE WEEK', 'Chores': 'Week'}, 'The wheel'),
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

      for (final MapEntry(key: tab, value: content) in tabs.entries) {
        await tester.tap(
          find.descendant(
            of: find.byType(MainTabBar),
            matching: find.text(tab),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(content), findsOneWidget);
      }

      await tester.tap(find.bySemanticsLabel(wheel));
      await tester.pumpAndSettle();
      expect(find.byType(WheelLockedCard), findsOneWidget);

      await tester.tap(find.byType(RoundBackButton));
      await tester.pumpAndSettle();
      expect(find.byType(MainTabBar), findsOneWidget);
    });
  }

  testWidgets('a new user meets the pig, signs in and creates a room', (
    tester,
  ) async {
    final backend = FakeBackend();
    await _start(tester, backend);

    await _tap(tester, find.text('Зазирнути'));
    await _tap(tester, find.text('Привіт, Грязнюлько!'));
    Future<void> spin() async {
      await _tap(tester, find.bySemanticsLabel('Крутити колесо'));
      // It stands for a moment before it shows the winner.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    await spin();
    await _tap(tester, find.text('Крутнути ще раз'));
    await spin();
    await _tap(tester, find.text('Хочу так зі своїми сусідами'));

    await _tap(tester, find.text('Продовжити з Google'));
    // The first name from Google is already there.
    expect(find.text('Влад'), findsOneWidget);
    await _tap(tester, find.bySemanticsLabel('Свинка 2'));
    await _tap(tester, find.text('Далі'));
    expect(backend.profile?.pig, Pig.bandana);

    await _tap(tester, find.text('Створити кімнату'));
    await _tap(tester, find.text('Квартира'));
    await _tap(tester, find.text('Далі'));
    await tester.enterText(find.byType(TextField), ' Кімната 214 ');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Помити вікна'));

    await _tap(tester, find.text('+ Додати свою справу'));
    await tester.enterText(find.byType(TextField), 'Нагодувати кота');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Щодня'));
    await _tap(tester, find.text('Додати справу · +3'));

    await _tap(tester, find.text('Створити кімнату'));
    final titles = [for (final chore in backend.chores) chore.title];
    expect(titles, contains('Винести сміття'));
    // Switched off by hand, and off in the template.
    expect(titles, isNot(contains('Помити вікна')));
    expect(titles, isNot(contains('Полити квіти')));
    expect(backend.chores.last.icon, ChoreIcon.pet);
    expect(backend.chores.last.schedule, EveryDays(1));

    expect(find.text('Кімната 214: усе готово!'), findsOneWidget);
    await _tap(tester, find.text('Пізніше'));
    expect(find.byType(MainTabBar), findsOneWidget);
    expect(find.text('Кімната 214'), findsOneWidget);
  });

  testWidgets('an invited user joins by the code, then leaves', (tester) async {
    final backend = FakeBackend(
      user: const AuthUser(id: 'vlad'),
      profile: const Profile(id: 'vlad', name: 'Влад', pig: Pig.plain),
      room: _room([_nazar]),
    );
    await _start(tester, backend);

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

    await _tap(tester, find.text('Вийти з акаунта'));
    await _tap(tester, find.text('Лишитися'));
    expect(backend.user, isNotNull);
    await _tap(tester, find.text('Вийти з акаунта'));
    await _tap(tester, find.text('Вийти'));
    expect(backend.user, isNull);
  });

  testWidgets('the wheel: leaves one out, spins, and the chore is theirs', (
    tester,
  ) async {
    final backend = FakeBackend(
      user: const AuthUser(id: 'vlad'),
      profile: _me,
      room: _room([_me, _nazar, _oleh]),
      chores: [
        Chore(
          id: 'a',
          title: 'Помити посуд',
          icon: ChoreIcon.dishes,
          points: 3,
          schedule: EveryDays(1, 23 * 60 + 59),
          createdBy: 'nazar',
          byWheel: true,
          dueAt: DateTime.now().copyWith(hour: 23, minute: 59).toUtc(),
        ),
      ],
    );
    await _start(tester, backend);
    await _tap(tester, find.text('Помити посуд'));
    await _tap(tester, find.text('Крутити колесо'));
    await tester.tap(find.text('У грі 3 з 3 · змінити'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Влад').last);
    await _tap(tester, find.text('Готово'));
    expect(find.text('У грі 2 з 3 · змінити'), findsOneWidget);
    await tester.tap(find.text('або просто натисни «Крутити»'));
    await tester.pumpAndSettle();
    // It stands for a moment before the winner comes.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final spin = backend.chores.single.spin!;
    expect(spin.among, ['nazar', 'oleh']);
    expect(find.text('КОЛЕСО ВИРІШИЛО!'), findsOneWidget);
    await _tap(tester, find.text('Зрозуміло'));
    await _scrollTo(tester, find.textContaining('обрало колесо'));
  });

  testWidgets('chores: does one, adds, calls, changes and deletes', (
    tester,
  ) async {
    Chore chore(String id, String title, {Schedule? schedule}) => Chore(
      id: id,
      title: title,
      icon: ChoreIcon.guess(title),
      points: 3,
      schedule: schedule ?? EveryDays(1, 23 * 60 + 59),
      createdBy: 'nazar',
      queue: const ['vlad', 'nazar'],
      dueAt: schedule == null
          ? DateTime.now().copyWith(hour: 23, minute: 59).toUtc()
          : null,
    );
    final backend = FakeBackend(
      user: const AuthUser(id: 'vlad'),
      profile: _me,
      room: _room([_me, _nazar]),
      chores: [
        chore('a', 'Помити посуд'),
        chore('b', 'Купити мило', schedule: const AsNeeded()),
      ],
    );
    await _start(tester, backend);
    await _scrollTo(tester, find.text('СЬОГОДНІ ТВОЯ ЧЕРГА'));
    await _tap(tester, find.text('Зроблено'));
    expect(find.text('Хрю! Чистота!'), findsOneWidget);
    expect(backend.done.single.by, 'vlad');
    await _tap(tester, find.text('На головну'));

    Finder tab(String label) => find.descendant(
      of: find.byType(MainTabBar),
      matching: find.text(label),
    );
    await _tap(tester, tab('Рейтинг'));
    await _scrollTo(tester, find.text('Влад'));
    await _tap(tester, tab('Справи'));
    await _scrollTo(tester, find.text('ВИКОНАНО СЬОГОДНІ · 1'));
    await _tap(tester, find.text('Тиждень'));
    expect(find.text('Помити посуд'), findsWidgets);

    await _tap(tester, find.bySemanticsLabel('Нова справа'));
    await tester.enterText(find.byType(TextField), 'Помити підлогу');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Важка'));
    await _tap(tester, find.text('Конкретна людина'));
    await _tap(tester, find.text('Назар'));
    await _tap(tester, find.text('Додати справу · +5'));
    expect(backend.chores.last.assigneeId, 'nazar');
    expect(backend.chores.last.points, 5);

    await _tap(tester, find.text('Усі'));
    await _tap(tester, find.text('Треба!'));
    expect(backend.chores[1].dueAt, isNotNull);
    // The toast covers the end of the list.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Помити підлогу'));
    await _tap(tester, find.text('Графік'));
    await _tap(tester, find.text('Свій графік'));
    await _tap(tester, find.text('Готово').last);
    await _tap(tester, find.text('Готово').last);
    await _tap(tester, find.text('1 тиждень'));
    await _tap(tester, find.text('Зберегти'));
    expect(backend.chores.last.schedule, isA<Weekdays>());
    expect(backend.chores.last.pausedUntil, isNotNull);

    await _tap(tester, find.text('Помити підлогу'));
    await _tap(tester, find.text('Видалити справу'));
    await _tap(
      tester,
      find.descendant(
        of: find.byType(ConfirmSheet),
        matching: find.text('Видалити справу'),
      ),
    );
    expect(backend.chores, hasLength(2));
  });
}
