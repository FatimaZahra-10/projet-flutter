import 'question.dart';

class Lesson {
  final String id; // ex: "bases", "salutation"
  final String title;
  final int order;
  final int xpReward;
  final List<Question> questions;

  /// ✅ Dépendance : ex "salutation" dépend de "bases"
  final String? requiredLessonId;

  Lesson({
    required this.id,
    required this.title,
    required this.order,
    required this.xpReward,
    required this.questions,
    this.requiredLessonId,
  });
}
