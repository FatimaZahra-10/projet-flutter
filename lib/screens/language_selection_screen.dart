import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../services/db_service.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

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
        title: const Text("Choisir une langue"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Se déconnecter",
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              // app.dart gère automatiquement le retour vers LoginScreen
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // 🌍 GRILLE DES LANGUES
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(20),
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              childAspectRatio: 0.9,
              children: [
                _languageCard(context, progress, db, uid, "fr", "Français", "🇫🇷"),
                _languageCard(context, progress, db, uid, "en", "English", "🇬🇧"),
                _languageCard(context, progress, db, uid, "es", "Español", "🇪🇸"),
                _languageCard(context, progress, db, uid, "ar", "العربية", "🇲🇦"),
                _languageCard(context, progress, db, uid, "de", "Deutsch", "🇩🇪"),
                _languageCard(context, progress, db, uid, "it", "Italiano", "🇮🇹"),
              ],
            ),
          ),

          // 🚪 SECTION LOGOUT (EN BAS)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text(
                  "Se déconnecter",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _languageCard(
    BuildContext context,
    ProgressProvider progress,
    DbService db,
    String uid,
    String languageId,
    String name,
    String flag,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () async {
        // 1️⃣ Sauvegarde langue
        await db.saveUserLanguage(
          uid: uid,
          languageId: languageId,
        );

        // 2️⃣ Mise à jour provider
        progress.selectedLanguage = languageId;
        progress.mustPickLanguage = false;

        // 3️⃣ Chargement des données
        await progress.loadLessonsFromLocal(languageId);
        await progress.loadProgress(uid);

        // ❌ PAS de Navigator
        // app.dart gère la redirection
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
            Text(flag, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Commencer",
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
