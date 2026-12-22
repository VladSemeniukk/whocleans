import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/firebase/emulator.dart';
import '../features/session/presentation/session_cubit.dart';
import '../firebase_options.dart';
import 'app.dart';
import 'di.dart';
import 'router/app_router.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A failure here is not swallowed: the rooms and the chores live in
  // Firebase, there is no app without it.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (useEmulator) {
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
  }
  // easy_localization must read its settings before App is built.
  await EasyLocalization.ensureInitialized();
  setupDi(prefs: await SharedPreferences.getInstance());
  final session = sl<SessionCubit>();
  runApp(App(router: createRouter(session), session: session));
}
