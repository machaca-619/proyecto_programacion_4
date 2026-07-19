import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions no está configurado para esta plataforma.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBQjNXQzuHG3Amj7KAdcurx27TUYRp_lVw',
    appId: '1:146765527453:web:345fc5db90c497eba2d774',
    messagingSenderId: '146765527453',
    projectId: 'prueba-6adf5',
    storageBucket: 'prueba-6adf5.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBQjNXQzuHG3Amj7KAdcurx27TUYRp_lVw',
    appId: '1:146765527453:android:c2ead0663248a9c7a2d774',
    messagingSenderId: '146765527453',
    projectId: 'prueba-6adf5',
    storageBucket: 'prueba-6adf5.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBQjNXQzuHG3Amj7KAdcurx27TUYRp_lVw',
    appId: '1:146765527453:web:54403356efc1bbf3a2d774',
    messagingSenderId: '146765527453',
    projectId: 'prueba-6adf5',
    storageBucket: 'prueba-6adf5.firebasestorage.app',
  );
}
