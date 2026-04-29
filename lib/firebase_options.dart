import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Fichier de configuration Firebase.
///
/// Remplace ce contenu avec la version générée par :
/// `flutterfire configure`
abstract final class DefaultFirebaseOptions {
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
        return linux;
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'Firebase n\'est pas configuré pour Fuchsia.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDCmhYkiOBjr-c9disEW3wqYxrgU2KNllU',
    appId: '1:308031237618:web:b13147885970922a938f6b',
    messagingSenderId: '308031237618',
    projectId: 'queue-virtuelle',
    authDomain: 'queue-virtuelle.firebaseapp.com',
    storageBucket: 'queue-virtuelle.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAlMMfwYO7zXRQguO2ftR6PKaVqE5EyAQ8',
    appId: '1:308031237618:android:8a1286f5e6a0d2eb938f6b',
    messagingSenderId: '308031237618',
    projectId: 'queue-virtuelle',
    storageBucket: 'queue-virtuelle.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDMVJX8H98E6PULiEGidrPKgsiquw951eM',
    appId: '1:308031237618:ios:f8101835a652d5c1938f6b',
    messagingSenderId: '308031237618',
    projectId: 'queue-virtuelle',
    storageBucket: 'queue-virtuelle.firebasestorage.app',
    iosBundleId: 'com.example.queueVirtuelle',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDMVJX8H98E6PULiEGidrPKgsiquw951eM',
    appId: '1:308031237618:ios:f8101835a652d5c1938f6b',
    messagingSenderId: '308031237618',
    projectId: 'queue-virtuelle',
    storageBucket: 'queue-virtuelle.firebasestorage.app',
    iosBundleId: 'com.example.queueVirtuelle',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDCmhYkiOBjr-c9disEW3wqYxrgU2KNllU',
    appId: '1:308031237618:web:c8f1156f45fa62bf938f6b',
    messagingSenderId: '308031237618',
    projectId: 'queue-virtuelle',
    authDomain: 'queue-virtuelle.firebaseapp.com',
    storageBucket: 'queue-virtuelle.firebasestorage.app',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    storageBucket: '',
  );
}