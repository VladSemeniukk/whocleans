import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../gen/locale_keys.gen.dart';
import '../../domain/entities/room.dart';

/// Opens the system share sheet with the code of [room]. [context] is of
/// the button: an iPad points the sheet at it.
void shareInvite(BuildContext context, Room room) {
  final box = context.findRenderObject() as RenderBox?;
  unawaited(
    SharePlus.instance.share(
      ShareParams(
        text: LocaleKeys.invite_message.tr(
          namedArgs: {'room': room.name, 'code': '${room.code}'},
        ),
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    ),
  );
}
