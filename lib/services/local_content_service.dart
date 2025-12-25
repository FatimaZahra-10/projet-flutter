import 'dart:convert';
import 'package:flutter/services.dart';

class LocalContentService {
  static Future<Map<String, dynamic>> loadLanguageData(String languageId) async {
    final path = 'assets/data/$languageId.json';
    final jsonStr = await rootBundle.loadString(path);
    return jsonDecode(jsonStr) as Map<String, dynamic>;
  }
}
