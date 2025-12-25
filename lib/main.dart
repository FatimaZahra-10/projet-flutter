import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/language_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: "AIzaSyBE0XPhtNaNeCzo0GzLN-v9K_T4NCYT3a8",
  authDomain: "lingua-flow-dceec.firebaseapp.com",
  projectId: "lingua-flow-dceec",
  storageBucket: "lingua-flow-dceec.firebasestorage.app",
  messagingSenderId: "1043971989734",
  appId: "1:1043971989734:web:665b9ffe0b59fe23a79b27",
  measurementId: "G-HPY7ZPC76P"
  ),
);


  runApp(
  MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => ProgressProvider()),
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
    ],
    child: const App(),
  ),
);

}
