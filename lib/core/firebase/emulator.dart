import 'dart:io';

/// `flutter run --dart-define=EMULATOR=true` works with the local Firebase
/// emulators (`firebase emulators:start`) and signs in without Google, as
/// the person in `EMULATOR_USER`. Never on in a store build.
const useEmulator = bool.fromEnvironment('EMULATOR');

const emulatorUser = String.fromEnvironment(
  'EMULATOR_USER',
  defaultValue: 'Влад',
);

/// The computer as the Android emulator sees it, or as the iOS one does.
String get emulatorHost => Platform.isAndroid ? '10.0.2.2' : 'localhost';
