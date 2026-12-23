import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:whocleans/app/app.dart';
import 'package:whocleans/app/router/main_tab_bar.dart';
import 'package:whocleans/app/router/routes.dart';
import 'package:whocleans/core/result/failure.dart';
import 'package:whocleans/features/auth/domain/entities/auth_user.dart';
import 'package:whocleans/features/chores/domain/entities/chore.dart';
import 'package:whocleans/features/chores/domain/entities/done_chore.dart';
import 'package:whocleans/features/chores/domain/entities/schedule.dart';
import 'package:whocleans/features/profile/domain/entities/pig.dart';
import 'package:whocleans/features/profile/domain/entities/profile.dart';

import '../helpers/text_checks.dart';
import '../helpers/fakes.dart';
import '../helpers/fonts.dart';
import '../helpers/start_app.dart';

/// Opens every screen on several phones, in both languages. It fails when
/// something does not fit, when a text lies over another one, or when a word
/// goes on on the next line.
///
/// With pictures of all of them in `build/screens`:
/// `tools/check.sh screens`.
const _pictures = bool.fromEnvironment('PICTURES');

const _phones = {
  // The smallest screen with the largest text of iOS.
  'small': (Size(360, 640), 3.0, FakeViewPadding.zero, 'uk'),
  'small_en': (Size(360, 640), 3.0, FakeViewPadding.zero, 'en'),
  'se': (Size(375, 667), 1.0, FakeViewPadding(top: 20), 'uk'),
  'iphone': (Size(402, 874), 1.0, FakeViewPadding(top: 62, bottom: 34), 'uk'),
  'iphone_en': (
    Size(402, 874),
    1.0,
    FakeViewPadding(top: 62, bottom: 34),
    'en',
  ),
  'android': (Size(412, 915), 1.3, FakeViewPadding(top: 24, bottom: 48), 'uk'),
  'tablet': (Size(820, 1180), 1.0, FakeViewPadding(top: 24), 'uk'),
};

/// A Wednesday.
final _now = DateTime(2026, 12, 23, 12);

const _signedIn = AuthUser(id: 'vlad', displayName: 'Влад');

Chore _chore(
  String id,
  String title, {
  int day = 23,
  int hour = 21,
  List<String> queue = const ['vlad', 'nazar', 'oleh'],
  bool byWheel = false,
  bool asNeeded = false,
}) => Chore(
  id: id,
  title: title,
  icon: ChoreIcon.guess(title),
  points: 3,
  schedule: asNeeded ? const AsNeeded() : EveryDays(2, hour * 60),
  createdBy: 'nazar',
  queue: queue,
  byWheel: byWheel,
  dueAt: asNeeded ? null : DateTime(2026, 12, day, hour).toUtc(),
);

DoneChore _done(String title, String by, int points, {int day = 23}) =>
    DoneChore(
      title: title,
      icon: ChoreIcon.guess(title),
      points: points,
      by: by,
      at: DateTime(2026, 12, day, 9).toUtc(),
    );

FakeBackend _busy() => FakeBackend(
  user: _signedIn,
  profile: vlad,
  room: roomOf([vlad, nazar, oleh]),
  chores: [
    _chore('a', 'Помити посуд'),
    _chore('b', 'Винести сміття', day: 22, queue: ['nazar', 'vlad', 'oleh']),
    _chore('c', 'Помити підлогу', hour: 20, queue: ['oleh', 'vlad', 'nazar']),
    _chore('d', 'Прибрати санвузол', hour: 22, byWheel: true),
    _chore('e', 'Помити вікна на кухні та в кімнаті', day: 25),
    _chore('f', 'Купити мило', asNeeded: true),
  ],
  done: [
    _done('Протерти плиту', 'vlad', 3),
    _done('Попрати рушники', 'nazar', 5, day: 22),
    _done('Полити квіти', 'oleh', 1, day: 21),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  for (final MapEntry(key: phone, value: (size, scale, padding, language))
      in _phones.entries) {
    Future<GoRouter> start(WidgetTester tester, FakeBackend backend) =>
        startApp(
          tester,
          backend,
          language: language,
          size: size,
          textScale: scale,
          padding: padding,
          clock: () => _now,
        );

    /// [whole]: with the usual size of text all of it is on the screen.
    Future<void> check(
      WidgetTester tester,
      String screen, {
      bool whole = false,
    }) async {
      await tester.pumpAndSettle();
      if (_pictures) await _picture(tester, '$phone/$screen');
      expect(
        coveredTexts(tester, over: [find.byType(MainTabBar)]),
        isEmpty,
        reason: 'Text over text: $screen on $phone',
      );
      if (scale > 2) return;
      expect(brokenWords(), isEmpty, reason: 'Words: $screen on $phone');
      if (whole) {
        for (final state in tester.stateList<ScrollableState>(
          find.byType(Scrollable).hitTestable(),
        )) {
          expect(
            state.position.maxScrollExtent,
            0,
            reason: 'Has to scroll: $screen on $phone',
          );
        }
      }
    }

    /// Opens [path] over the page that is there.
    Future<void> open(
      WidgetTester tester,
      GoRouter router,
      String path, {
      Object? extra,
    }) async {
      router.push<void>(path, extra: extra).ignore();
      await tester.pumpAndSettle();
    }

    String text(String uk, String en) => language == 'uk' ? uk : en;

    group(phone, () {
      testWidgets('before the room', (tester) async {
        final backend = FakeBackend();
        final router = await start(tester, backend);
        await check(tester, '01_onboarding', whole: true);
        router.go(Routes.meet);
        await check(tester, '02_meet', whole: true);
        router.go(Routes.demoWheel);
        await check(tester, '03_demo_wheel', whole: true);
        await tap(
          tester,
          find.bySemanticsLabel(text('Крутити колесо', 'Spin the wheel')),
        );
        await tester.pump(const Duration(seconds: 1));
        await check(tester, '04_demo_winner', whole: true);
        await tap(
          tester,
          find.text(
            text(
              'Хочу так зі своїми сусідами',
              'I want this with my roommates',
            ),
          ),
        );
        await check(tester, '05_sign_in', whole: true);

        backend
          ..user = _signedIn
          ..changed();
        await check(tester, '06_profile');
        backend
          ..profile = const Profile(id: 'vlad', name: 'Влад', pig: Pig.plain)
          ..changed();
        await check(tester, '07_room_choice');
        router.go(Routes.joinRoom);
        await check(tester, '08_join');
        router.go(Routes.createRoom);
        await check(tester, '09_templates');
        await tap(tester, find.text(text('Квартира', 'Flat')));
        await tap(tester, find.text(text('Далі', 'Next')));
        await check(tester, '10_create_room');
      });

      testWidgets('in the room', (tester) async {
        final router = await start(tester, _busy());
        await check(tester, '20_home');
        router.go(Routes.rating);
        await check(tester, '21_rating');
        router.go(Routes.chores);
        await check(tester, '22_chores_today');
        await tap(tester, find.text(text('Тиждень', 'Week')));
        await check(tester, '23_chores_week');
        await tap(tester, find.text(text('Усі', 'All')));
        await check(tester, '24_chores_all');
        await tap(tester, find.text('Помити посуд'));
        await check(tester, '25_edit_chore');
      });

      testWidgets('over the tabs', (tester) async {
        final router = await start(tester, _busy());
        await open(tester, router, Routes.room);
        await check(tester, '30_room');
        await tap(tester, find.text(text('Вийти з кімнати', 'Leave the room')));
        await check(tester, '31_leave_room', whole: true);
        await tap(tester, find.text(text('Лишитися', 'Stay')));
        await tap(tester, find.text(text('Вийти з акаунта', 'Sign out')));
        await check(tester, '32_sign_out', whole: true);
        await tap(tester, find.text(text('Лишитися', 'Stay')));
        router.pop();
        await open(tester, router, Routes.newChore);
        await check(tester, '33_new_chore');
        router.pop();
        await open(tester, router, Routes.choreDone, extra: 3);
        await check(tester, '34_chore_done', whole: true);
        router.go(Routes.home);
        await open(tester, router, Routes.wheel, extra: 'd');
        await check(tester, '35_wheel', whole: true);
        await tester.tap(
          find.bySemanticsLabel(text('Крутити колесо', 'Spin the wheel')),
        );
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 1));
        await check(tester, '36_winner', whole: true);
      });

      testWidgets('quiet days', (tester) async {
        final later = _chore('e', 'Помити вікна', day: 25);
        for (final (name, people, chores, done) in [
          ('40_home_alone', [vlad], [_chore('a', 'Помити посуд')], 0),
          ('41_home_free', [vlad, nazar], [later], 0),
          ('42_home_done', [vlad, nazar], [later], 2),
          ('43_home_empty', [vlad, nazar], <Chore>[], 0),
        ]) {
          await start(
            tester,
            FakeBackend(
              user: _signedIn,
              profile: vlad,
              room: roomOf(people),
              chores: chores,
              done: [
                for (var i = 0; i < done; i++) _done('Помити посуд', 'vlad', 3),
              ],
            ),
          );
          await check(tester, name);
        }
      });

      testWidgets('failures', (tester) async {
        for (final (name, failure) in [
          ('50_offline', const NetworkFailure()),
          ('51_broken', const UnexpectedFailure()),
        ]) {
          await start(tester, _busy()..failure = failure);
          await check(tester, name);
        }
      });
    });
  }
}

Future<void> _picture(WidgetTester tester, String name) async {
  debugDisableShadows = false;
  tester.binding.renderViews.first.markNeedsPaint();
  // The pictures come from the asset bundle, outside the fake clock.
  for (var i = 0; i < 2; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump();
  }
  RenderObject object = tester.renderObject(find.byType(App));
  while (!object.isRepaintBoundary) {
    object = object.parent!;
  }
  // ignore: invalid_use_of_protected_member
  final layer = object.layer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(object.paintBounds, pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/screens/$name.png');
    await file.create(recursive: true);
    await file.writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
  debugDisableShadows = true;
}
