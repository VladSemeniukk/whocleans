import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whocleans/app/app.dart';
import 'package:whocleans/app/router/app_router.dart';
import 'package:whocleans/app/router/main_tab_bar.dart';

import '../helpers/fonts.dart';
import '../helpers/localized.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final (language, tabs, wheel) in [
    ('uk', ['Головна', 'Рейтинг', 'Справи'], 'Колесо'),
    ('en', ['Home', 'Rating', 'Chores'], 'The wheel'),
  ]) {
    testWidgets('opens every tab and the wheel ($language)', (tester) async {
      // The smallest phone, with the largest text of iOS: nothing overflows.
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      await pumpAndLoadTranslations(
        tester,
        App(router: createRouter(), phoneLanguages: [Locale(language)]),
      );
      await tester.pumpAndSettle();

      for (final tab in tabs.reversed) {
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
}
