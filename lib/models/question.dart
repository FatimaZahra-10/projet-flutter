class Question {
  final String text;
  final List<String> options;
  final int answerIndex;

  Question({
    required this.text,
    required this.options,
    required this.answerIndex,
  });

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      // 🔹 Texte de la question
      text: map['text']?.toString() ?? '',

      // 🔹 LIRE "option" (Firestore)
      options: map['option'] is List
          ? List<String>.from(
              (map['option'] as List).map((e) => e.toString()),
            )
          : [],

      // 🔹 Index de la bonne réponse
      answerIndex: map['answerIndex'] is int
          ? map['answerIndex']
          : int.tryParse(map['answerIndex']?.toString() ?? '0') ?? 0,
    );
  }
}
