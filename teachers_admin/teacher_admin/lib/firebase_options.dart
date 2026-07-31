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
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBLGXWfWFRfHhweZm0CgRT4kPPxEzw2ck8',
    appId: '1:536193390039:web:9605c236d06e4a1e8c2792',
    messagingSenderId: '536193390039',
    projectId: 'smart-school-8c163',
    databaseURL: 'https://smart-school-8c163-default-rtdb.firebaseio.com',
    storageBucket: 'smart-school-8c163.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBLGXWfWFRfHhweZm0CgRT4kPPxEzw2ck8',
    appId: '1:536193390039:android:9605c236d06e4a1e8c2792',
    messagingSenderId: '536193390039',
    projectId: 'smart-school-8c163',
    databaseURL: 'https://smart-school-8c163-default-rtdb.firebaseio.com',
    storageBucket: 'smart-school-8c163.firebasestorage.app',
  );
}
