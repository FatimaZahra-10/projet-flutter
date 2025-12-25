class LanguageModel {
  final String id;
  final String name;
  final String flag;

  LanguageModel({
    required this.id,
    required this.name,
    required this.flag,
  });

  factory LanguageModel.fromFirestore(String id, Map<String, dynamic> data) {
    return LanguageModel(
      id: id,
      name: data['name'],
      flag: data['flag'],
    );
  }
}
