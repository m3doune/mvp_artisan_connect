// Auto-generated Firebase options stub.
// Replace with `flutterfire configure` output when Firebase project is set up.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web. '
        'Run `flutterfire configure` to generate Firebase options.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macOS. '
          'Run `flutterfire configure` to generate Firebase options.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Windows. '
          'Run `flutterfire configure` to generate Firebase options.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for Linux. '
          'Run `flutterfire configure` to generate Firebase options.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'TODO_REPLACE_WITH_FIREBASE_API_KEY',
    appId: 'TODO_REPLACE_WITH_FIREBASE_APP_ID',
    messagingSenderId: 'TODO_REPLACE_WITH_SENDER_ID',
    projectId: 'TODO_REPLACE_WITH_PROJECT_ID',
    storageBucket: 'TODO_REPLACE_WITH_STORAGE_BUCKET',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'TODO_REPLACE_WITH_FIREBASE_API_KEY',
    appId: 'TODO_REPLACE_WITH_FIREBASE_APP_ID',
    messagingSenderId: 'TODO_REPLACE_WITH_SENDER_ID',
    projectId: 'TODO_REPLACE_WITH_PROJECT_ID',
    storageBucket: 'TODO_REPLACE_WITH_STORAGE_BUCKET',
    iosBundleId: 'com.artisanconnect.artisanconnect',
  );
}
