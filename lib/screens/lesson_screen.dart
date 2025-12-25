import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import 'lesson_result_screen.dart';

class LessonScreen extends StatefulWidget {
  final Map<String, dynamic> lesson;

  const LessonScreen({super.key, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int index = 0;

  int? selectedIndex;
  String textAnswer = "";

  bool answered = false;
  bool isCorrect = false;
  bool showError = false;

  List get questions => widget.lesson['questions'];

  Map<String, dynamic> get currentQuestion => questions[index];

  // ===================== CHECK ANSWER =====================
  void _checkAnswerQcm(int selected) {
    final correctAnswer = currentQuestion['answer'];
    final selectedOption = currentQuestion['options'][selected];

    setState(() {
      selectedIndex = selected;
      answered = true;

      if (selectedOption == correctAnswer) {
        isCorrect = true;
        showError = false;
      } else {
        isCorrect = false;
        showError = true;
      }
    });
  }

  // ===================== NEXT QUESTION =====================
  void _nextQuestion() {
    if (!isCorrect) return;

    if (index < questions.length - 1) {
      setState(() {
        index++;
        selectedIndex = null;
        textAnswer = "";
        answered = false;
        isCorrect = false;
        showError = false;
      });
    } else {
      _finishLesson();
    }
  }

  // ===================== FINISH LESSON =====================
  Future<void> _finishLesson() async {
    final auth = context.read<AuthProvider>();
    final progress = context.read<ProgressProvider>();
    final uid = auth.user?.uid;
    if (uid == null) return;

    final xp = questions.fold<int>(
      0,
      (sum, q) => sum + (q['xp'] as int),
    );

    await progress.addXp(uid, xp);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LessonResultScreen(xp: xp),
      ),
    );
  }

  // ===================== OPTION COLOR =====================
  Color _getOptionColor(int i) {
    if (selectedIndex == null) {
      return Colors.grey.shade200;
    }

    final option = currentQuestion['options'][i];
    final correct = currentQuestion['answer'];

    if (option == correct && isCorrect) {
      return Colors.green.shade300;
    }

    if (i == selectedIndex && !isCorrect) {
      return Colors.red.shade300;
    }

    return Colors.grey.shade200;
  }

  @override
  Widget build(BuildContext context) {
    final q = currentQuestion;
    final isQcm = q['type'] == 'qcm';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson['title']),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===== PROGRESS =====
            LinearProgressIndicator(
              value: (index + 1) / questions.length,
              minHeight: 8,
            ),
            const SizedBox(height: 30),

            // ===== QUESTION =====
            Text(
              q['question'],
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // ===== QCM =====
            if (isQcm)
              ...List.generate(q['options'].length, (i) {
                return GestureDetector(
                  onTap: () {
                    if (!isCorrect) {
                      _checkAnswerQcm(i);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _getOptionColor(i),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Text(
                      q['options'][i],
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                );
              }),

            // ===== MESSAGE ERREUR =====
            if (showError)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  "❌ Mauvaise réponse, réessaie",
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            const Spacer(),

            // ===== BOUTON SUIVANT =====
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isCorrect ? _nextQuestion : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isCorrect ? Colors.green : Colors.grey,
                ),
                child: Text(
                  index == questions.length - 1
                      ? "Terminer"
                      : "Suivant",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
