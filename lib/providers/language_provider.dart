import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/language_model.dart';

class LanguageProvider extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;

  List<LanguageModel> languages = [];
  bool loading = false;
  LanguageModel? selectedLanguage;

  Future<void> loadLanguages() async {
    loading = true;
    notifyListeners();

    final snap = await _db
        .collection('languages')
        .orderBy('order')
        .get();

    languages = snap.docs
        .map((d) => LanguageModel.fromFirestore(d.id, d.data()))
        .toList();

    loading = false;
    notifyListeners();
  }

  void selectLanguage(LanguageModel lang) {
    selectedLanguage = lang;
    notifyListeners();
  }
}
