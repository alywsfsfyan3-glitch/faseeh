import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../domain/irab_models.dart';
import 'irab_data.dart';

class IrabRepository {
  static Future<List<IrabQuestion>> loadBank({bool shuffle = true}) async {
    try {
      final raw = await rootBundle.loadString('assets/data/irab_bank.json');
      final list = jsonDecode(raw) as List<dynamic>;
      final items = list.map((e) => _fromJson(e as Map<String, dynamic>)).toList();
      if (items.isEmpty) return List<IrabQuestion>.from(kIrabQuestions);
      if (shuffle) items.shuffle(Random());
      return items;
    } catch (_) {
      final fallback = List<IrabQuestion>.from(kIrabQuestions);
      if (shuffle) fallback.shuffle(Random());
      return fallback;
    }
  }

  static IrabQuestion _fromJson(Map<String, dynamic> json) {
    final diffName = (json['difficulty'] ?? 'easy').toString();
    final difficulty = IrabDifficulty.values.firstWhere(
      (d) => d.name == diffName,
      orElse: () => IrabDifficulty.easy,
    );
    final typeName = (json['type'] ?? 'multipleChoice').toString();
    final type = typeName == 'freeText'
        ? IrabQuestionType.freeText
        : IrabQuestionType.multipleChoice;
    final options = List<String>.from(json['options'] ?? const []);
    if (type == IrabQuestionType.multipleChoice && options.length > 1) {
      options.shuffle(Random());
    }
    return IrabQuestion(
      id: json['id'].toString(),
      sentence: json['sentence'].toString(),
      targetWord: json['targetWord'].toString(),
      difficulty: difficulty,
      type: type,
      options: options,
      correctAnswer: json['correctAnswer'].toString(),
      acceptedAnswers: List<String>.from(json['acceptedAnswers'] ?? const []),
      ruleTitle: json['ruleTitle'].toString(),
      explanation: json['explanation'].toString(),
      alternativeNote: json['alternativeNote']?.toString(),
      xpReward: (json['xpReward'] as num?)?.toInt() ?? 10,
    );
  }
}
