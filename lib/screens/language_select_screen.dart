import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../services/db_service.dart';

class LanguageSelectScreen extends StatelessWidget {
  const LanguageSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final progress = context.read<ProgressProvider>();
    final db = DbService();

    final uid = auth.user?.uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text("Utilisateur non connecté")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Choisis une langue"),
        centerTitle: true,
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(20),
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: 0.9,
        children: [
          _langCard(context, db, progress, uid,
              id: "fr", name: "Français", flag: "🇫🇷"),
          _langCard(context, db, progress, uid,
              id: "en", name: "English", flag: "🇬🇧"),
          _langCard(context, db, progress, uid,
              id: "es", name: "Español", flag: "🇪🇸"),
        ],
      ),
    );
  }

  Widget _langCard(
    BuildContext context,
    DbService db,
    ProgressProvider progress,
    String uid, {
    required String id,
    required String name,
    required String flag,
  }) {
    return GestureDetector(
      onTap: () async {
        await db.saveUserLanguage(uid: uid, languageId: id);

        progress.selectedLanguage = id;
        await progress.loadLessonsFromLocal(id);
        await progress.loadProgress(uid);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(flag, style: const TextStyle(fontSize: 50)),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Commencer",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
