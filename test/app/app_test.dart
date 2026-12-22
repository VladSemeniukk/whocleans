import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whocleans/app/app.dart';
import 'package:whocleans/app/router/app_router.dart';

import '../helpers/localized.dart';

void main() {
  for (final (language, tabs) in [
    ('uk', ['Головна', 'Рейтинг', 'Справи']),
    ('en', ['Home', 'Rating', 'Chores']),
  ]) {
    testWidgets('starts and opens every tab ($language)', (tester) async {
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
            of: find.byType(NavigationBar),
            matching: find.text(tab),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.widgetWithText(AppBar, tab), findsOneWidget);
      }
    });
  }
}
