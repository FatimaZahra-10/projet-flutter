import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/xp_chip.dart';
import 'lesson_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final progress = context.read<ProgressProvider>();
      final uid = auth.user?.uid;

      if (uid == null) return;

      if (progress.selectedLanguage != null) {
        progress.loadLessonsFromLocal(progress.selectedLanguage!);
        progress.loadProgress(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final isLoading = progress.loadingLessons || progress.loadingProgress;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes leçons"),
        leading: IconButton(
          icon: const Icon(Icons.language),
          onPressed: () {
  context.read<ProgressProvider>().forcePickLanguage();
  Navigator.pushReplacementNamed(context, '/languages');
},

        ),
        actions: [
          XpChip(
            xp: progress.userXp,
            streak: progress.userStreak,
            level: progress.userLevel,
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : _roadmap(progress),
    );
  }

  Widget _roadmap(ProgressProvider progress) {
    if (progress.lessons.isEmpty) {
      return const Center(child: Text("Aucune leçon"));
    }

    return Stack(
      children: [
        // ✅ UNE SEULE LIGNE CONTINUE derrière toute la liste
        Align(
          alignment: Alignment.center,
          child: Container(
            width: 6,
            margin: const EdgeInsets.only(top: 10, bottom: 10),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),

        // ✅ La liste par-dessus
        ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 30),
          itemCount: progress.lessons.length,
          itemBuilder: (context, index) {
            final lesson = progress.lessons[index];
            final isLeft = index % 2 == 0;

            return _RoadmapItem(
              title: (lesson['title'] ?? 'Leçon').toString(),
              isLeft: isLeft,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonScreen(lesson: lesson),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _RoadmapItem extends StatelessWidget {
  final String title;
  final bool isLeft;
  final VoidCallback onTap;

  const _RoadmapItem({
    required this.title,
    required this.isLeft,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // centre de l’écran (là où est la ligne)
    final centerX = MediaQuery.of(context).size.width / 2;

    return SizedBox(
      height: 170,
      child: Stack(
        children: [
          // ✅ Petit connecteur horizontal vers la bulle
          Positioned(
            top: 65, // hauteur du centre de la bulle
            left: isLeft ? centerX - 2 : centerX,
            right: isLeft ? null : (MediaQuery.of(context).size.width - centerX) - 2,
            child: Align(
              alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                width: 90,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),

          // ✅ Bulle gauche/droite
          Align(
            alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 35),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 95,
                        height: 95,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.25),
                              blurRadius: 18,
                              spreadRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.play_arrow,
                            color: Colors.white, size: 44),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
