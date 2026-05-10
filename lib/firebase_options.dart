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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCk3vOr-dVLhCKzvvRL2scls_OLJg-TiR0',
    appId: '1:838876201590:android:e58b0ecb71845ea0ef9557',
    messagingSenderId: '838876201590',
    projectId: 'adhimedspharama',
    storageBucket: 'adhimedspharama.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDLFpB4WwTYPY-ckcIuZb1lEW06RkglWzQ',
    appId: '1:838876201590:ios:c10838e3e2eee2adef9557',
    messagingSenderId: '838876201590',
    projectId: 'adhimedspharama',
    storageBucket: 'adhimedspharama.firebasestorage.app',
    iosBundleId: 'com.adhimedsvendor.application',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDJ2f8aEa4UxW_mER1Ok9Msq4pdxdawPSQ',
    appId: '1:838876201590:web:1d57370a0652a3a3ef9557',
    messagingSenderId: '838876201590',
    projectId: 'adhimedspharama',
    authDomain: 'adhimedspharama.firebaseapp.com',
    storageBucket: 'adhimedspharama.firebasestorage.app',
    measurementId: 'G-216HEL83J1',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDLFpB4WwTYPY-ckcIuZb1lEW06RkglWzQ',
    appId: '1:838876201590:ios:c10838e3e2eee2adef9557',
    messagingSenderId: '838876201590',
    projectId: 'adhimedspharama',
    storageBucket: 'adhimedspharama.firebasestorage.app',
    iosBundleId: 'com.adhimedsvendor.application',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDJ2f8aEa4UxW_mER1Ok9Msq4pdxdawPSQ',
    appId: '1:838876201590:web:dc81b0d308500595ef9557',
    messagingSenderId: '838876201590',
    projectId: 'adhimedspharama',
    authDomain: 'adhimedspharama.firebaseapp.com',
    storageBucket: 'adhimedspharama.firebasestorage.app',
    measurementId: 'G-G98CVF82FQ',
  );

}