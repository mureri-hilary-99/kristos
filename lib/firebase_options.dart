// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return android;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCW-jTHOxyDZwxLfMEbm0L39HR29woA084',
    appId: '1:348923238697:android:be6fddda54802b65d1bf38',
    messagingSenderId: '348923238697',
    projectId: 'krisros-app',
    storageBucket: 'krisros-app.firebasestorage.app',
  );
}
