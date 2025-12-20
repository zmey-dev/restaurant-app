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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCyOtxR4qwZdrSpkD8N95rroeD__08pPVk',
    appId: '1:354134082998:web:80f1a4e60e47fcc17f6d17',
    messagingSenderId: '354134082998',
    projectId: 'picodegallo-prod',
    authDomain: 'picodegallo-prod.firebaseapp.com',
    storageBucket: 'picodegallo-prod.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCyOtxR4qwZdrSpkD8N95rroeD__08pPVk',
    appId: '1:354134082998:android:80f1a4e60e47fcc17f6d17',
    messagingSenderId: '354134082998',
    projectId: 'picodegallo-prod',
    storageBucket: 'picodegallo-prod.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC3YBldFXxaHEcgWZHhEn0kWmHs8SVcng0',
    appId: '1:354134082998:ios:b80c2136ae97ef787f6d17',
    messagingSenderId: '354134082998',
    projectId: 'picodegallo-prod',
    storageBucket: 'picodegallo-prod.firebasestorage.app',
    iosBundleId: 'com.gallotexmex.picogallo',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC3YBldFXxaHEcgWZHhEn0kWmHs8SVcng0',
    appId: '1:354134082998:ios:b80c2136ae97ef787f6d17',
    messagingSenderId: '354134082998',
    projectId: 'picodegallo-prod',
    storageBucket: 'picodegallo-prod.firebasestorage.app',
    iosBundleId: 'com.gallotexmex.picogallo',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCyOtxR4qwZdrSpkD8N95rroeD__08pPVk',
    appId: '1:354134082998:web:80f1a4e60e47fcc17f6d17',
    messagingSenderId: '354134082998',
    projectId: 'picodegallo-prod',
    authDomain: 'picodegallo-prod.firebaseapp.com',
    storageBucket: 'picodegallo-prod.firebasestorage.app',
  );
}
