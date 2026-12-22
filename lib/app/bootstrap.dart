import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';
import 'app.dart';
import 'di.dart';
import 'router/app_router.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A failure here is not swallowed: the rooms and the chores live in
  // Firebase, there is no app without it.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // easy_localization must read its settings before App is built.
  await EasyLocalization.ensureInitialized();
  setupDi(prefs: await SharedPreferences.getInstance());
  runApp(App(router: createRouter()));
}
