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
import 'package:whocleans/features/chores/domain/chore_board.dart';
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
  int points = 3,
  (String, int)? offer,
  String? spunFor,
  Swap? swap,
}) => Chore(
  id: id,
  title: title,
  icon: ChoreIcon.guess(title),
  points: points,
  swap: swap,
  offer: switch (offer) {
    (final by, final points) => PointsOffer(points: points, by: by),
    null => null,
  },
  spin: spunFor == null
      ? null
      : Spin(
          dueAt: DateTime(2026, 12, day, hour).toUtc(),
          among: ['nazar', 'vlad'],
          winner: spunFor,
          by: 'nazar',
        ),
  schedule: asNeeded ? const AsNeeded() : EveryDays(2, hour * 60),
  createdBy: 'nazar',
  queue: queue,
  byWheel: byWheel,
  dueAt: asNeeded ? null : DateTime(2026, 12, day, hour).toUtc(),
);

/// [votes]: somebody objected, the first of them.
DoneChore _done(
  String title,
  String by,
  int points, {
  int day = 23,
  int hour = 8,
  Map<String, bool>? votes,
}) => DoneChore(
  id: '$title$by',
  week: '2026-12-21',
  title: title,
  icon: ChoreIcon.guess(title),
  points: points,
  by: by,
  at: DateTime(2026, 12, day, hour).toUtc(),
  objection: votes == null
      ? null
      : Objection(
          by: votes.keys.first,
          at: DateTime(2026, 12, day, 10, 30).toUtc(),
          text: 'У раковині лишились тарілки',
          votes: votes,
        ),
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
        coveredTexts(
          tester,
          over: [find.byType(MainTabBar), find.byType(SnackBar)],
        ),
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
        await open(
          tester,
          router,
          Routes.choreDone,
          extra: (
            points: 3,
            countsAt: DateTime(2026, 12, 23, 15),
            unpaid: false,
          ),
        );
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

      testWidgets('fair points', (tester) async {
        final window = _chore(
          'w',
          'Помити вікна на кухні',
          offer: ('nazar', 5),
        );
        final mine = _chore('m', 'Купити мило', offer: ('vlad', 3), points: 0);
        final waiting = _done('Помити посуд', 'oleh', 3, hour: 10);
        final disputed = _done(
          'Прибрати санвузол',
          'nazar',
          5,
          votes: {'oleh': false},
        );
        final rejected = _done(
          'Протерти плиту',
          'vlad',
          3,
          votes: {'nazar': false, 'oleh': false},
        );
        final spun = _chore('s', 'Винести сміття', spunFor: 'nazar');
        final router = await start(
          tester,
          FakeBackend(
            user: _signedIn,
            profile: vlad,
            room: roomOf([vlad, nazar, oleh]),
            chores: [window, mine, spun],
            done: [waiting, disputed, rejected],
          ),
        );
        await check(tester, '60_home_asks');
        router.go(Routes.chores);
        await check(tester, '61_chores_asks');
        await tap(tester, find.text('Винести сміття'));
        await tap(tester, find.text(text('Змінити справу', 'Edit the chore')));
        await check(tester, '62_edit_after_spin');
        router.go(Routes.home);
        await open(tester, router, Routes.offer, extra: window);
        await check(tester, '63_offer', whole: true);
        router.pop();
        await open(tester, router, Routes.entry, extra: waiting);
        await check(tester, '64_entry_waiting', whole: true);
        await tap(tester, find.text(text('Заперечити', 'Object')));
        await check(tester, '65_object', whole: true);
        await tap(tester, find.text(text('Скасувати', 'Cancel')));
        router.pop();
        await open(tester, router, Routes.entry, extra: disputed);
        await check(tester, '66_entry_vote');
        router.pop();
        await open(tester, router, Routes.entry, extra: rejected);
        await check(tester, '67_entry_redo', whole: true);
        router.pop();
        await open(
          tester,
          router,
          Routes.choreDone,
          extra: (points: 0, countsAt: null, unpaid: true),
        );
        await check(tester, '68_done_without_points', whole: true);
      });

      testWidgets('swaps', (tester) async {
        final trash = _chore('t', 'Винести сміття');
        final dishes = _chore(
          'd',
          'Помити посуд',
          day: 24,
          points: 5,
          queue: ['nazar', 'vlad', 'oleh'],
        );
        final floor = _chore(
          'f',
          'Помити підлогу',
          queue: ['oleh', 'vlad', 'nazar'],
        );
        final backend = FakeBackend(
          user: _signedIn,
          profile: vlad,
          room: roomOf([vlad, nazar, oleh]),
          chores: [trash, dishes, floor],
        );
        final router = await start(tester, backend);
        await check(tester, '70_home_swap');

        /// Scrolls down to the button on the card first.
        Future<void> openSwap() async {
          final button = find.text(text('Обмін', 'Swap'));
          await tester.scrollUntilVisible(
            button,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tap(tester, button);
        }

        await openSwap();
        await check(tester, '71_swap_sheet', whole: true);
        final ask = find.text(text('Попросити · Назар', 'Ask · Назар'));
        await tester.ensureVisible(ask);
        await tap(tester, ask);
        final asked = backend.chores.first.swap!;
        expect(asked.to, 'nazar');
        expect(asked.inReturn!.choreId, 'd');
        await check(tester, '72_home_asked');
        await openSwap();
        await check(tester, '73_swap_wait', whole: true);
        await tap(tester, find.text(text('Зачекаю', 'I’ll wait')));

        await backend.choreRepository.answerSwap(
          roomId: 'r1',
          ask: SwapAsk(chore: backend.chores.first, inReturn: dishes),
          agree: true,
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(
          find.text(
            text(
              'Обмін прийнято · Назар: «Винести сміття»',
              'It’s a deal · Назар: “Винести сміття”',
            ),
          ),
          findsOneWidget,
        );
        await check(tester, '74_home_agreed');
        router.go(Routes.chores);
        await tester.pumpAndSettle();
        await tap(tester, find.text(text('Тиждень', 'Week')));
        await check(tester, '75_week_swapped');
      });

      testWidgets('swaps of the neighbours', (tester) async {
        final trash = _chore('t', 'Винести сміття');
        Swap swap(String from, {SwapReturn? inReturn}) => Swap(
          dueAt: trash.dueAt!,
          from: from,
          to: 'vlad',
          inReturn: inReturn,
        );
        final wanted = _chore(
          't',
          'Винести сміття',
          queue: ['nazar', 'vlad', 'oleh'],
          swap: swap(
            'nazar',
            inReturn: SwapReturn(
              choreId: 'w',
              dueAt: DateTime(2026, 12, 25, 21).toUtc(),
            ),
          ),
        );
        final favour = _chore(
          'g',
          'Полити квіти',
          queue: ['oleh', 'vlad', 'nazar'],
          swap: swap('oleh'),
        );
        final mine = _chore('w', 'Помити вікна на кухні', day: 25, points: 5);
        final router = await start(
          tester,
          FakeBackend(
            user: _signedIn,
            profile: vlad,
            room: roomOf([vlad, nazar, oleh]),
            chores: [wanted, favour, mine],
          ),
        );
        await check(tester, '76_home_swap_asks');
        await open(
          tester,
          router,
          Routes.swap,
          extra: SwapAsk(chore: wanted, inReturn: mine),
        );
        await check(tester, '77_swap_page');
        router.pop();
        await open(
          tester,
          router,
          Routes.swap,
          extra: SwapAsk(chore: favour, inReturn: null),
        );
        await check(tester, '78_favour_page');
        await tap(tester, find.text(text('Виручу', 'I’ll help')));
        await check(tester, '79_home_helping');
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
