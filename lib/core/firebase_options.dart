import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

const firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyAVhMvSIiVtXzkgeDeChRNOs_WzvI0LkW8',
  authDomain: 'daysthatcount-27055.firebaseapp.com',
  projectId: 'daysthatcount-27055',
  storageBucket: 'daysthatcount-27055.firebasestorage.app',
  messagingSenderId: '715500494673',
  appId: '1:715500494673:web:fbbf5a240f1900b64d7d70',
);

const androidFirebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyAwWBOZKnRO9J0CtEa-WDKmCyvr48kEQeA',
  appId: '1:715500494673:android:89f0ff7a8c6b4f814d7d70',
  messagingSenderId: '715500494673',
  projectId: 'daysthatcount-27055',
  storageBucket: 'daysthatcount-27055.firebasestorage.app',
);

FirebaseOptions get currentFirebaseOptions =>
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? androidFirebaseOptions
        : firebaseOptions;
