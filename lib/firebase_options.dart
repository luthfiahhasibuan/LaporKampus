import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCizx9XscRWkzZ4PAKh5oap9_EWO9JMeIc',
    appId: '1:883581816330:web:7044909e137e58380ed9f3',
    messagingSenderId: '883581816330',
    projectId: 'lapor-kampus-47050',
    authDomain: 'lapor-kampus-47050.firebaseapp.com',
    storageBucket: 'lapor-kampus-47050.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDMwSoLOvuaKmxHpK2VN5D3l_Chi5MuCHI',
    appId: '1:883581816330:android:bdc848281087b5330ed9f3',
    messagingSenderId: '883581816330',
    projectId: 'lapor-kampus-47050',
    storageBucket: 'lapor-kampus-47050.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBLH-U7_9J3ceynw7rw8m7x3-6jCCIepI0',
    appId: '1:883581816330:ios:a8e2c73ad81bf34a0ed9f3',
    messagingSenderId: '883581816330',
    projectId: 'lapor-kampus-47050',
    storageBucket: 'lapor-kampus-47050.firebasestorage.app',
    iosBundleId: 'com.example.laporKampus',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBLH-U7_9J3ceynw7rw8m7x3-6jCCIepI0',
    appId: '1:883581816330:ios:a8e2c73ad81bf34a0ed9f3',
    messagingSenderId: '883581816330',
    projectId: 'lapor-kampus-47050',
    storageBucket: 'lapor-kampus-47050.firebasestorage.app',
    iosBundleId: 'com.example.laporKampus',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCizx9XscRWkzZ4PAKh5oap9_EWO9JMeIc',
    appId: '1:883581816330:web:a7320a93cdde98750ed9f3',
    messagingSenderId: '883581816330',
    projectId: 'lapor-kampus-47050',
    authDomain: 'lapor-kampus-47050.firebaseapp.com',
    storageBucket: 'lapor-kampus-47050.firebasestorage.app',
  );
}
