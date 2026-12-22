import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

const _android = MethodChannel('dev.vladsemeniuk.whocleans/share');

/// Opens the system share sheet. [context] is of the button: an iPad points
/// the sheet at it.
void shareText(BuildContext context, String text) {
  if (defaultTargetPlatform == TargetPlatform.android) {
    // See MainActivity.kt for why not share_plus.
    unawaited(_android.invokeMethod<void>('shareText', text));
    return;
  }
  final box = context.findRenderObject() as RenderBox?;
  unawaited(
    SharePlus.instance.share(
      ShareParams(
        text: text,
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    ),
  );
}
