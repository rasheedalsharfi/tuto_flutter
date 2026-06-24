import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD6suAydgbqDv2Nx5kEYQJ_QBw_e8rLKv0',
    appId: '1:263027733231:web:09e801d6757a734cf8211a',
    messagingSenderId: '263027733231',
    projectId: 'tuto-d2d74',
    authDomain: 'tuto-d2d74.firebaseapp.com',
    storageBucket: 'tuto-d2d74.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD6suAydgbqDv2Nx5kEYQJ_QBw_e8rLKv0',
    appId: '1:263027733231:android:e98776e8922689ddf8211a',
    messagingSenderId: '263027733231',
    projectId: 'tuto-d2d74',
    storageBucket: 'tuto-d2d74.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD6suAydgbqDv2Nx5kEYQJ_QBw_e8rLKv0',
    appId: '1:263027733231:ios:a02d4320124d79eaf8211a',
    messagingSenderId: '263027733231',
    projectId: 'tuto-d2d74',
    storageBucket: 'tuto-d2d74.firebasestorage.app',
    iosBundleId: 'com.example.tuto',
  );
}
