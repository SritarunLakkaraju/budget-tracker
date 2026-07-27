// File generated normally by the FlutterFire CLI.
//
// This is a PLACEHOLDER. It lets the project compile before you've created
// a Firebase project, but Firestore calls will fail at runtime until you
// replace this file for real by running, from the project root:
//
//   dart pub global activate flutterfire_cli   # one-time
//   flutterfire configure
//
// That command creates a Firebase project (or reuses one), registers the
// Android/iOS apps, and overwrites this file with real API keys and IDs.
// See the setup steps in README.md for the full walkthrough.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'This project is configured for Android and iOS only. '
        'Run `flutterfire configure` and add a web app if you need web support.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for $defaultTargetPlatform. '
          'Run `flutterfire configure` to add this platform.',
        );
    }
  }

  // ---------------------------------------------------------------------
  // PLACEHOLDER VALUES — replace by running `flutterfire configure`.
  // ---------------------------------------------------------------------

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD7O3WWvejuckBRv015lDtA4UtaYmxAkYU',
    appId: '1:1181605814:android:2969ab402910b98491ab17',
    messagingSenderId: '1181605814',
    projectId: 'budget-tracker-applicati-2db25',
    storageBucket: 'budget-tracker-applicati-2db25.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDZ4gosBQKoBb3G-0Y4EMH4EXVUzyUmmTg',
    appId: '1:1181605814:ios:cccffcebfe08754191ab17',
    messagingSenderId: '1181605814',
    projectId: 'budget-tracker-applicati-2db25',
    storageBucket: 'budget-tracker-applicati-2db25.firebasestorage.app',
    androidClientId: '1181605814-quitgta2qdt8fje1orvorpa7p9253de1.apps.googleusercontent.com',
    iosClientId: '1181605814-h0dema8at9fej2a2d7f4g73b829fb05d.apps.googleusercontent.com',
    iosBundleId: 'com.sritarun.budgetTracker',
  );
}
