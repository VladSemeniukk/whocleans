import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// The languages of the app. The phone languages pick one of them, see
/// [forPhone].
abstract final class AppLocales {
  static const uk = Locale('uk');
  static const en = Locale('en');

  static const supported = [uk, en];

  /// `uk.json`, `en.json`.
  static const path = 'assets/translations';

  /// The first of the phone [languages] the app has, by language only
  /// (`uk_UA` is [uk]). English when it has none of them: it is understood
  /// more widely than Ukrainian by someone whose phone is in another
  /// language.
  static Locale forPhone(List<Locale> languages) {
    for (final language in languages) {
      for (final locale in supported) {
        if (locale.languageCode == language.languageCode) return locale;
      }
    }
    return en;
  }
}

/// Loads the translations for the phone language (see
/// [AppLocales.forPhone]), also when it changes while the app runs, and
/// gives them to the [MaterialApp] in [child]:
/// pass it [AppLocalizationContext.appLocalizationDelegates] and
/// `context.locale`.
class AppLocalization extends StatelessWidget {
  const AppLocalization({super.key, required this.child, this.phoneLanguages});

  /// A builder or a widget whose context is below this one.
  final Widget child;

  /// The phone languages, most preferred first. For tests; `null` reads
  /// them from the phone.
  final List<Locale>? phoneLanguages;

  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: AppLocales.supported,
      // The package would only look at the first phone language.
      startLocale: AppLocales.forPhone(
        phoneLanguages ?? WidgetsBinding.instance.platformDispatcher.locales,
      ),
      // For a text missing in en.json.
      fallbackLocale: AppLocales.uk,
      path: AppLocales.path,
      // `uk_UA` and `uk` both use uk.json.
      useOnlyLangCode: true,
      // «1 справа, 2 справи, 5 справ»: by the rules of the language.
      ignorePluralRules: false,
      // There is no language picker: always follow the phone.
      saveLocale: false,
      child: _FollowPhoneLanguage(child: child),
    );
  }
}

/// Switches the texts when the phone language changes while the app runs:
/// Android keeps the app open, and the package reads the phone language
/// only at launch.
class _FollowPhoneLanguage extends StatefulWidget {
  const _FollowPhoneLanguage({required this.child});

  final Widget child;

  @override
  State<_FollowPhoneLanguage> createState() => _FollowPhoneLanguageState();
}

class _FollowPhoneLanguageState extends State<_FollowPhoneLanguage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (locales == null) return;
    final language = AppLocales.forPhone(locales);
    if (language != context.locale) unawaited(context.setLocale(language));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Rebuilds [child] when the language changes. Our texts come from
/// `LocaleKeys.x.tr()`, which does not make a widget depend on the
/// language: without this only the widgets that rebuild for another
/// reason would get the new texts, and a screen would mix two languages.
///
/// Put it under the [MaterialApp] (its `builder`): there the language
/// changes only once the new texts are loaded. Every widget rebuilds but
/// keeps its state (typed text, scroll, the screens under this one).
class RebuildOnLanguageChange extends StatefulWidget {
  const RebuildOnLanguageChange({super.key, required this.child});

  final Widget child;

  @override
  State<RebuildOnLanguageChange> createState() =>
      _RebuildOnLanguageChangeState();
}

class _RebuildOnLanguageChangeState extends State<RebuildOnLanguageChange> {
  Locale? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context);
    if (_language != null && language != _language) {
      _rebuildBelow(context as Element);
    }
    _language = language;
  }

  static void _rebuildBelow(Element element) {
    element.visitChildren((child) {
      child.markNeedsBuild();
      _rebuildBelow(child);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

extension AppLocalizationContext on BuildContext {
  /// Our texts, then Material widgets (date picker, dialogs) in the same
  /// language. Not `context.localizationDelegates`: it brings the
  /// flutter_localizations delegates, which do not translate material_ui
  /// widgets.
  List<LocalizationsDelegate<Object?>> get appLocalizationDelegates => [
    EasyLocalization.of(this)!.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];
}
