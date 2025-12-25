import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/db_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  final DbService _db = DbService();

  User? user;
  bool initialized = false;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    // 🔴 FORCE LOGOUT À CHAQUE RUN (DEV ONLY)
    await _service.logout();

    _service.authStateChanges().listen((u) async {
      user = u;

      if (user != null) {
        await _db.ensureUserDoc(
          uid: user!.uid,
          email: user!.email ?? "unknown",
        );
      }

      initialized = true;
      notifyListeners(); // 🔥 TRÈS IMPORTANT
    });
  }

  Future<void> login(String email, String password) async {
    await _service.login(email, password);
    // ❌ rien ici → authStateChanges s’en charge
  }

  Future<void> register(String email, String password) async {
    await _service.register(email, password);
  }

  Future<void> logout() async {
    await _service.logout();
  }
}
