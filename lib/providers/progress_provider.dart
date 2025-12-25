import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/db_service.dart';
import '../services/local_content_service.dart';

class ProgressProvider extends ChangeNotifier {
  final DbService _db = DbService();

  // ------------------------
  // STATE
  // ------------------------
  List<Map<String, dynamic>> lessons = [];
  Set<String> completedLessonIds = {};

  int userXp = 0;
  int userLevel = 1;
  int userStreak = 0;

  bool loadingLessons = false;
  bool loadingProgress = false;

  int get completedLessonsCount => completedLessonIds.length;
  // ------------------------
  // LANGUE
  // ------------------------
  String? selectedLanguage;

  /// ✅ TRUE = afficher écran choix langue
  bool mustPickLanguage = true;

  bool languageLoaded = false;
  bool _loadingLanguage = false;

  // ------------------------
  // LOAD USER LANGUAGE
  // ------------------------
  Future<void> loadUserLanguage(String uid) async {
    if (_loadingLanguage || languageLoaded) return;

    _loadingLanguage = true;

    final data = await _db.getUserStats(uid);

    selectedLanguage = data['selectedLanguage'];

    // 🔴 Même si une langue existe → on force le choix
    mustPickLanguage = true;

    languageLoaded = true;
    _loadingLanguage = false;
    notifyListeners();
  }

  // ------------------------
  // LOAD LESSONS (JSON LOCAL)
  // ------------------------
  Future<void> loadLessonsFromLocal(String languageId) async {
    loadingLessons = true;
    notifyListeners();

    final data = await LocalContentService.loadLanguageData(languageId);
    lessons = List<Map<String, dynamic>>.from(data['lessons']);

    loadingLessons = false;
    notifyListeners();
  }

  // ------------------------
  // LOAD USER PROGRESS
  // ------------------------
  Future<void> loadProgress(String uid) async {
    loadingProgress = true;
    notifyListeners();

    final stats = await _db.getUserStats(uid);

    userXp = (stats['xp'] ?? 0) as int;
    userLevel = (stats['level'] ?? 1) as int;
    userStreak = (stats['streak'] ?? 0) as int;

    final completed = stats['completedLessonIds'];
    if (completed is List) {
      completedLessonIds = completed.map((e) => e.toString()).toSet();
    }

    loadingProgress = false;
    notifyListeners();
  }

  // ------------------------
  // ADD XP
  // ------------------------
  Future<void> addXp(String uid, int xp) async {
    userXp += xp;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({'xp': userXp}, SetOptions(merge: true));

    notifyListeners();
  }

  // ------------------------
  // COMPLETE LESSON
  // ------------------------
 Future<void> completeLesson({
  required String uid,
  required Map<String, dynamic> lesson,
}) async {
  final lessonId = lesson['id'];

  // ⛔ Déjà comptée → on ignore
  if (completedLessonIds.contains(lessonId)) return;

  // ✅ 1 LEÇON = +1
  completedLessonIds.add(lessonId);

  await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .set(
    {
      'completedLessonIds': completedLessonIds.toList(),
    },
    SetOptions(merge: true),
  );

  notifyListeners();
}

void forcePickLanguage() {
  mustPickLanguage = true;
  selectedLanguage = null;
  lessons = [];
  notifyListeners();
}


  // ------------------------
// UNLOCK LOGIC (FORCÉ)
// ------------------------
bool isUnlocked(Map<String, dynamic> lesson) {
  return true; // 🔓 TOUT EST TOUJOURS ACCESSIBLE
}


  bool isDone(Map<String, dynamic> lesson) {
    return completedLessonIds.contains(lesson['id']);
  }
}
