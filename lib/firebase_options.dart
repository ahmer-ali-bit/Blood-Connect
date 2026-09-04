// ignore_for_file: type=lint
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
    apiKey: 'AIzaSyAlxa9t79aezLpntSkSCE3cNQCLtH3V2-E',
    appId: '1:341917984642:web:69c700bb43451c23ae119b',
    messagingSenderId: '341917984642',
    projectId: 'blood-connect-269d4',
    authDomain: 'blood-connect-269d4.firebaseapp.com',
    storageBucket: 'blood-connect-269d4.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB7hUNAWH4RwUXL4jf8uvrxZwIUUQ0GwfQ',
    appId: '1:341917984642:android:ba174558f71ec539ae119b',
    messagingSenderId: '341917984642',
    projectId: 'blood-connect-269d4',
    storageBucket: 'blood-connect-269d4.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD3Ac27MxodfsmeLGmUBw3xme8B1fBH21Q',
    appId: '1:341917984642:ios:bfa330b0811ff374ae119b',
    messagingSenderId: '341917984642',
    projectId: 'blood-connect-269d4',
    storageBucket: 'blood-connect-269d4.firebasestorage.app',
    androidClientId:
        '341917984642-q1kstm4jotrvfpkgcacd4r3q7usj0rp4.apps.googleusercontent.com',
    iosClientId:
        '341917984642-2llhqmjug74nrp3njmfjb9rtgu1mne7u.apps.googleusercontent.com',
    iosBundleId: 'com.example.bloodConnect',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyD3Ac27MxodfsmeLGmUBw3xme8B1fBH21Q',
    appId: '1:341917984642:ios:bfa330b0811ff374ae119b',
    messagingSenderId: '341917984642',
    projectId: 'blood-connect-269d4',
    storageBucket: 'blood-connect-269d4.firebasestorage.app',
    androidClientId:
        '341917984642-q1kstm4jotrvfpkgcacd4r3q7usj0rp4.apps.googleusercontent.com',
    iosClientId:
        '341917984642-2llhqmjug74nrp3njmfjb9rtgu1mne7u.apps.googleusercontent.com',
    iosBundleId: 'com.example.bloodConnect',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAlxa9t79aezLpntSkSCE3cNQCLtH3V2-E',
    appId: '1:341917984642:web:41cdfb7c77b22e4cae119b',
    messagingSenderId: '341917984642',
    projectId: 'blood-connect-269d4',
    authDomain: 'blood-connect-269d4.firebaseapp.com',
    storageBucket: 'blood-connect-269d4.firebasestorage.app',
  );
}
