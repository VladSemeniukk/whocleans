import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/firebase/emulator.dart';

/// Asks the user for a Google account.
abstract interface class GoogleIdToken {
  /// `null` when the user closed the window.
  Future<String?> request();

  Future<void> forget();
}

class RealGoogleIdToken implements GoogleIdToken {
  RealGoogleIdToken({required this.iosClientId});

  /// Android takes its own from google-services.json.
  final String? iosClientId;

  late final Future<void> _ready = GoogleSignIn.instance.initialize(
    clientId: iosClientId,
  );

  @override
  Future<String?> request() async {
    await _ready;
    try {
      final account = await GoogleSignIn.instance.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<void> forget() async {
    await _ready;
    await GoogleSignIn.instance.signOut();
  }
}

/// The Auth emulator takes an unsigned token with any name.
class EmulatorGoogleIdToken implements GoogleIdToken {
  const EmulatorGoogleIdToken();

  @override
  Future<String?> request() async => jsonEncode({
    'sub': 'emulator-$emulatorUser',
    'email': 'user${emulatorUser.hashCode}@example.com',
    'email_verified': true,
    'name': emulatorUser,
  });

  @override
  Future<void> forget() async {}
}
