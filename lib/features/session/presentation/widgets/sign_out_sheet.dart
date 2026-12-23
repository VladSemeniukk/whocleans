import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/confirm_sheet.dart';
import '../../../../gen/locale_keys.gen.dart';

/// Asks before the sign-out, like before leaving the room.
Future<bool> showSignOutSheet(BuildContext context) => showConfirmSheet(
  context,
  title: LocaleKeys.signOut_title.tr(),
  consequences: [LocaleKeys.signOut_kept.tr(), LocaleKeys.signOut_back.tr()],
  confirm: LocaleKeys.signOut_confirm.tr(),
  cancel: LocaleKeys.signOut_stay.tr(),
);
