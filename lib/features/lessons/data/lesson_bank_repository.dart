import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/lesson_bank_models.dart';

class LessonBankRepository {
  static Future<List<BankLesson>> loadLevel1() async {
    try {
      final raw = await rootBundle.loadString('assets/data/lessons_l1_bank.json');
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => _fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return const [];
    }
  }

  static BankLesson _fromJson(Map<String, dynamic> j) => BankLesson(
        id: j['id'].toString(),
        level: (j['level'] as num).toInt(),
        order: (j['order'] as num).toInt(),
        title: j['title'].toString(),
        subtitle: j['subtitle'].toString(),
        summary: j['summary'].toString(),
        examples: (j['examples'] as List<dynamic>)
            .map((e) => BankLessonExample(phrase: e['phrase'].toString(), label: e['label'].toString(), note: e['note'].toString()))
            .toList(),
        solvedExamples: (j['solvedExamples'] as List<dynamic>)
            .map((s) => BankSolvedExample(sentence: s['sentence'].toString(), breakdown: s['breakdown'].toString()))
            .toList(),
        quizzes: (j['quizzes'] as List<dynamic>)
            .map((q) => BankLessonQuiz(question: q['question'].toString(), options: List<String>.from(q['options'] ?? const []), correctIndex: (q['correctIndex'] as num).toInt(), explanation: q['explanation'].toString()))
            .toList(),
        xpReward: (j['xpReward'] as num?)?.toInt() ?? 30,
      );
}
