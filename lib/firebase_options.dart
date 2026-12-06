import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Configuración de conexión a Firebase Cloud Firestore para BiblioGest.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC7djB1qrK0CQQnTFPuM90eTvN1mjyoVoU',
    appId: '1:63477082722:web:9821f475e967e783097f3b',
    messagingSenderId: '63477082722',
    projectId: 'bibliogest-app',
    authDomain: '://firebaseapp.com',
    storageBucket: 'bibliogest-app.firebasestorage.app',
  );
}

