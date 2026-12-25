import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/irab_guide_models.dart';

class IrabGuideRepository {
  static Future<List<IrabTopic>> loadTopics() async {
    try {
      final raw = await rootBundle.loadString('assets/data/irab_guide_bank.json');
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => _topicFromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return const [];
    }
  }

  static IrabTopic _topicFromJson(Map<String, dynamic> j) => IrabTopic(
        id: j['id'].toString(),
        title: j['title'].toString(),
        category: j['category'].toString(),
        subtitle: j['subtitle'].toString(),
        definition: j['definition'].toString(),
        quickTip: j['quickTip'].toString(),
        cases: (j['cases'] as List<dynamic>)
            .map((c) => IrabCase(
                  caseTitle: c['caseTitle'].toString(),
                  when: c['when'].toString(),
                  why: c['why'].toString(),
                  sign: c['sign'].toString(),
                  example: c['example'].toString(),
                  parsing: c['parsing'].toString(),
                ))
            .toList(),
        quiz: (j['quiz'] as List<dynamic>)
            .map((q) => IrabTopicQuiz(
                  question: q['question'].toString(),
                  options: List<String>.from(q['options'] ?? const []),
                  correctIndex: (q['correctIndex'] as num).toInt(),
                  explanation: q['explanation'].toString(),
                ))
            .toList(),
      );
}
