import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../gen/locale_keys.gen.dart';

/// Empty for now: the screen comes from Figma in a later MVP stage.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(LocaleKeys.home_title.tr())));
  }
}
