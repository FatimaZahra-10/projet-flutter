import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/language_model.dart';
import '../models/question.dart';
import '../models/lesson.dart';

class DbService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =========================
  // ✅ LANGUAGES
  // =========================

  Future<List<LanguageModel>> fetchLanguages() async {
    final snap = await _db.collection('languages').orderBy('order').get();

    return snap.docs
        .map((d) => LanguageModel.fromFirestore(d.id, d.data()))
        .toList();
  }

  Future<void> saveUserLanguage({
    required String uid,
    required String languageId,
  }) async {
    await _db.collection('users').doc(uid).set({
      'selectedLanguage': languageId,
    }, SetOptions(merge: true));
  }

  Future<String?> getUserLanguage(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data()?['selectedLanguage'] as String?;
  }

  // =========================
  // ✅ LESSONS (SAFE VERSION)
  // =========================

  Future<List<Lesson>> fetchLessonsForLanguage(String languageId) async {
    final lessonsSnap = await _db
        .collection('languages')
        .doc(languageId)
        .collection('lessons')
        .get();

    final List<Lesson> lessons = [];

    for (final doc in lessonsSnap.docs) {
      final data = doc.data();

      final int order = data['order'] is int
          ? data['order']
          : int.tryParse(data['order']?.toString() ?? '0') ?? 0;

      final String title = data['title']?.toString() ?? 'Lesson';

      final int xpReward = data['xpReward'] is int
          ? data['xpReward']
          : int.tryParse(data['xpReward']?.toString() ?? '10') ?? 10;

      // ✅ dépendance
      final String? requiredLessonId = data['requiredLessonId']?.toString();

      // 🔹 QUESTIONS
      final questionsSnap = await doc.reference.collection('questions').get();

      final questions = questionsSnap.docs
          .map((q) => Question.fromMap(q.data()))
          .toList();

      lessons.add(
        Lesson(
          id: doc.id,
          title: title,
          order: order,
          xpReward: xpReward,
          questions: questions,
          requiredLessonId: requiredLessonId,
        ),
      );
    }

    lessons.sort((a, b) => a.order.compareTo(b.order));
    return lessons;
  }

  // =========================
  // ✅ PROGRESS
  // =========================

  Future<void> saveProgress({
    required String userId,
    required String lessonId,
    required int lessonOrder,
    required int xp,
  }) async {
    final ref = _db.collection('progress').doc(userId);

    await _db.runTransaction((t) async {
      final snap = await t.get(ref);

      if (!snap.exists) {
        t.set(ref, {
          // ✅ nouveau
          'completedLessonIds': [lessonId],

          // ✅ compat ancien
          'completedLessons': [lessonOrder],

          'totalXp': xp,
        });
      } else {
        t.update(ref, {
          // ✅ nouveau
          'completedLessonIds': FieldValue.arrayUnion([lessonId]),

          // ✅ compat ancien
          'completedLessons': FieldValue.arrayUnion([lessonOrder]),

          'totalXp': FieldValue.increment(xp),
        });
      }
    });
  }

  Future<Map<String, dynamic>> getProgress(String userId) async {
    final doc = await _db.collection('progress').doc(userId).get();
    return doc.exists ? (doc.data() ?? {}) : {};
  }

  // =========================
  // ✅ USERS / STATS
  // =========================

  Future<Map<String, dynamic>> getUserStats(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists ? (doc.data() ?? {}) : {};
  }

  int _computeLevel(int xp) {
    if (xp < 100) return 1;
    if (xp < 220) return 2;
    if (xp < 370) return 3;
    if (xp < 550) return 4;
    return 5 + ((xp - 550) ~/ 250);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _isYesterday(DateTime last, DateTime now) {
    final l = _dayOnly(last);
    final n = _dayOnly(now);
    return n.difference(l).inDays == 1;
  }

  Future<void> applyLessonCompletionToUser({
    required String uid,
    required int xpEarned,
  }) async {
    final ref = _db.collection('users').doc(uid);

    await _db.runTransaction((t) async {
      final snap = await t.get(ref);

      if (!snap.exists) {
        t.set(ref, {
          'xp': xpEarned,
          'level': _computeLevel(xpEarned),
          'streak': 1,
          'lastActive': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        return;
      }

      final data = snap.data() ?? {};
      final currentXp = (data['xp'] ?? 0) as int;
      final currentStreak = (data['streak'] ?? 0) as int;

      DateTime? lastActive;
      final ts = data['lastActive'];
      if (ts is Timestamp) lastActive = ts.toDate();

      final now = DateTime.now();

      int newStreak;
      if (lastActive == null) {
        newStreak = 1;
      } else if (_isSameDay(lastActive, now)) {
        newStreak = currentStreak == 0 ? 1 : currentStreak;
      } else if (_isYesterday(lastActive, now)) {
        newStreak = currentStreak + 1;
      } else {
        newStreak = 1;
      }

      final newXp = currentXp + xpEarned;
      final newLevel = _computeLevel(newXp);

      t.update(ref, {
        'xp': newXp,
        'level': newLevel,
        'streak': newStreak,
        'lastActive': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> ensureUserDoc({
    required String uid,
    required String email,
  }) async {
    final ref = _db.collection('users').doc(uid);
    final snap = await ref.get();

    if (!snap.exists) {
      await ref.set({
        'email': email,
        'xp': 0,
        'level': 1,
        'streak': 0,
        'lastActive': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
