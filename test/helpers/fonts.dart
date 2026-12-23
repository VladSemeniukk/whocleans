import 'dart:io';

import 'package:flutter/services.dart';
import 'package:whocleans/gen/fonts.gen.dart';

/// Loads the app's fonts, so text takes the room it takes on a phone. The
/// test font draws every letter 1 em wide and makes false overflows. Call it
/// in `setUpAll`.
Future<void> loadAppFonts() async {
  for (final (family, folder) in [
    (FontFamily.manrope, 'manrope'),
    (FontFamily.firaSansExtraCondensed, 'fira_sans_extra_condensed'),
  ]) {
    final loader = FontLoader(family);
    for (final file in Directory(
      'assets/fonts/$folder',
    ).listSync().whereType<File>()) {
      if (!file.path.endsWith('.ttf')) continue;
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  }
  // Its icons, for the pictures of the screens.
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}
