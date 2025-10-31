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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - \''
          'you can reconfigure this by running the FlutterFire CLI again.\'',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - \''
          'you can reconfigure this by running the FlutterFire CLI again.\'',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.\'',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAf__b5CFr_HyE2svDEaJi9AHps_7rEHlM',
    appId: '1:871282879454:web:da4c1e2c3d61262cb64b4f',
    messagingSenderId: '871282879454',
    projectId: 'studio-4978464444-3fae6',
    authDomain: 'studio-4978464444-3fae6.firebaseapp.com',
    storageBucket: 'studio-4978464444-3fae6.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAf__b5CFr_HyE2svDEaJi9AHps_7rEHlM',
    appId: '1:871282879454:android:871282879454',
    messagingSenderId: '871282879454',
    projectId: 'studio-4978464444-3fae6',
    storageBucket: 'studio-4978464444-3fae6.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAf__b5CFr_HyE2svDEaJi9AHps_7rEHlM',
    appId: '1:871282879454:ios:871282879454',
    messagingSenderId: '871282879454',
    projectId: 'studio-4978464444-3fae6',
    storageBucket: 'studio-4978464444-3fae6.appspot.com',
    iosClientId: 'com.googleusercontent.apps.871282879454-somehash',
    iosBundleId: 'com.example.myapp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAf__b5CFr_HyE2svDEaJi9AHps_7rEHlM',
    appId: '1:871282879454:ios:871282879454',
    messagingSenderId: '871282879454',
    projectId: 'studio-4978464444-3fae6',
    storageBucket: 'studio-4978464444-3fae6.appspot.com',
    iosClientId: 'com.googleusercontent.apps.871282879454-somehash',
    iosBundleId: 'com.example.myapp',
  );
}
