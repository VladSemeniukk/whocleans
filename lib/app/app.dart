import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_localization.dart';
import '../core/ui/theme/app_theme.dart';
import '../features/session/presentation/session_cubit.dart';
import '../gen/locale_keys.gen.dart';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.router,
    required this.session,
    this.phoneLanguages,
  });

  final GoRouter router;
  final SessionCubit session;

  /// The phone languages, most preferred first. For tests; `null` reads
  /// them from the phone.
  final List<Locale>? phoneLanguages;

  @override
  Widget build(BuildContext context) {
    // The context below AppLocalization knows the language.
    return AppLocalization(
      phoneLanguages: phoneLanguages,
      child: Builder(
        builder: (context) => MaterialApp.router(
          // With the context, so the name follows a language change.
          onGenerateTitle: (context) =>
              LocaleKeys.appTitle.tr(context: context),
          localizationsDelegates: context.appLocalizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          // The only theme for now, whatever the phone setting. The second
          // one: docs/architecture.md, «Теми».
          theme: AppTheme.light,
          routerConfig: router,
          // Every screen gets the new texts when the phone language changes.
          builder: (context, child) => BlocProvider.value(
            value: session,
            // For the screens without an AppBar, which sets the same.
            child: AnnotatedRegion(
              value: AppTheme.systemOverlay(Theme.of(context).brightness),
              child: RebuildOnLanguageChange(child: child!),
            ),
          ),
        ),
      ),
    );
  }
}
