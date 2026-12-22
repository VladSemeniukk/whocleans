import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'app_dimens.dart';

/// The space under the lowest button of a screen or a sheet. Call it above
/// the Scaffold, which hides the keyboard from its body.
///
/// The home indicator area of an iPhone (34) is enough on its own. On
/// Android the gesture area is lower and the three buttons (48) are solid,
/// so our button needs more room.
double bottomGap(BuildContext context) {
  final media = MediaQuery.of(context);
  if (media.viewInsets.bottom > 0) return AppSpacing.s16;
  final inset = media.padding.bottom;
  return inset > 40 ? inset + AppSpacing.s16 : math.max(AppSpacing.s32, inset);
}
