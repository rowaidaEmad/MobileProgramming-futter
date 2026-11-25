import 'package:firebase_core/firebase_core.dart';

// Local Firebase emulators need no account or real API key.
// For cloud Firebase, replace this file using flutterfire configure,
// and run with --dart-define=USE_FIREBASE_EMULATORS=false.
class DefaultFirebaseOptions {
  static const currentPlatform = FirebaseOptions(
    apiKey: 'demo-api-key',
    appId: '1:1234567890:android:1234567890abcdef',
    messagingSenderId: '1234567890',
    projectId: 'demo-wanderly',
    databaseURL: 'https://demo-wanderly.firebaseio.com',
  );
}
