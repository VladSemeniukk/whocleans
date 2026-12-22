import 'package:easy_localization/easy_localization.dart';

import '../../gen/locale_keys.gen.dart';
import '../result/failure.dart';

extension FailureText on Failure {
  /// What a screen shows for this failure, in the app language. A screen
  /// with a better text for its own case (a wrong room code) shows that.
  String get text => switch (this) {
    NetworkFailure() => LocaleKeys.errors_network.tr(),
    _ => LocaleKeys.errors_generic.tr(),
  };
}
