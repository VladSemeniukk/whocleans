import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/share_text.dart';
import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/room.dart';

/// Shares the code of [room]. [context] is of the button.
void shareInvite(BuildContext context, Room room) => shareText(
  context,
  LocaleKeys.invite_message.tr(
    namedArgs: {'room': room.name, 'code': '${room.code}'},
  ),
);
