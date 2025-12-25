import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/progress_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/language_selection_screen.dart';
import 'theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
      ],
      child: Consumer2<AuthProvider, ProgressProvider>(
        builder: (context, auth, progress, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: _decideHome(auth, progress),
          );
        },
      ),
    );
  }

  Widget _decideHome(AuthProvider auth, ProgressProvider progress) {
    // ⏳ Auth pas prête
    if (!auth.initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // 🔴 Pas connecté
    if (auth.user == null) {
      return const LoginScreen();
    }

    // 🟠 Charger langue (une seule fois)
    if (!progress.languageLoaded) {
      progress.loadUserLanguage(auth.user!.uid);
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // 🔵 ÉCRAN CHOIX LANGUE
    if (progress.mustPickLanguage || progress.selectedLanguage == null) {
      return const LanguageSelectionScreen();
    }

    // 🟢 HOME
    return const HomeScreen();
  }
}
