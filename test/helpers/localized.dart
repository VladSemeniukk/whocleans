import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:whocleans/core/l10n/app_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps [widget], which has [AppLocalization] in it, and waits until the
/// translations are loaded: they come from the asset bundle, outside the
/// fake clock of the test. Call `EasyLocalization.ensureInitialized()`
/// first.
Future<void> pumpAndLoadTranslations(WidgetTester tester, Widget widget) async {
  await tester.runAsync(() => tester.pumpWidget(widget));
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

/// [home] in a [MaterialApp] with the app texts in [language].
Future<void> pumpLocalized(
  WidgetTester tester, {
  required Widget home,
  ThemeData? theme,
  TransitionBuilder? builder,
  Locale language = AppLocales.uk,
}) async {
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  await pumpAndLoadTranslations(
    tester,
    AppLocalization(
      phoneLanguages: [language],
      child: Builder(
        builder: (context) => MaterialApp(
          localizationsDelegates: context.appLocalizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: theme,
          builder: builder,
          home: home,
        ),
      ),
    ),
  );
}
