// File generated as a starting point based on the google-services.json
// you provided. Run `flutterfire configure --project=arco-66bd8` to
// regenerate this file properly (it will also register/configure the
// iOS app, which is required to publish on the App Store).
//
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'run flutterfire configure to add web support.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Valores extraídos do google-services.json enviado.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBzuZrzyaFX8VwMZvwSsrZvutqAwU09P3k',
    appId: '1:384678205993:android:67a4f50b95dc4e40d95a38',
    messagingSenderId: '384678205993',
    projectId: 'arcodidatico-4d297',
    storageBucket: 'arcodidatico-4d297.firebasestorage.app',
  );

  // PLACEHOLDER — o app iOS ainda não existe no projeto Firebase.
  // Rode `flutterfire configure` para registrar o app iOS e substituir
  // estes valores automaticamente (apiKey e appId reais, bundle id etc).

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD0aiH1ZIYO_NykgHvhN3St8ee3C_F6Cp8',
    appId: '1:384678205993:ios:d38619e90acc151cd95a38',
    messagingSenderId: '384678205993',
    projectId: 'arcodidatico-4d297',
    storageBucket: 'arcodidatico-4d297.firebasestorage.app',
    iosBundleId: 'dm.developer.edu2.arco',
  );
}
