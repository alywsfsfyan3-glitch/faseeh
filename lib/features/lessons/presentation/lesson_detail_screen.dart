import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/lessons_data.dart';

class LessonDetailScreen extends StatefulWidget {
  final String lessonId;
  const LessonDetailScreen({super.key, required this.lessonId});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  int? _selectedOption;
  bool _checked = false;

  @override
  Widget build(BuildContext context) {
    final lesson = findLessonById(widget.lessonId);
    if (lesson == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('الدرس')),
        body: const Center(child: Text('الدرس غير موجود')),
      );
    }
    final isCorrect = _selectedOption == lesson.quiz.correctIndex;
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('الشرح المبسط', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 8),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(lesson.content, style: const TextStyle(fontSize: 15, height: 1.7)))),
            const SizedBox(height: 16),
            const Text('أمثلة توضيحية', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 8),
            ...lesson.examples.map((e) => Card(child: ListTile(title: Text(e.sentence, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(e.explanation)))),
            const SizedBox(height: 16),
            const Text('أمثلة محلولة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 8),
            ...lesson.solvedExamples.map((e) => Card(color: AppColors.accentSoft, child: ListTile(title: Text(e.sentence, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)), subtitle: Text(e.explanation)))),
            const SizedBox(height: 16),
            const Text('اختبار قصير', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lesson.quiz.question, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...List.generate(lesson.quiz.options.length, (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => setState(() { _selectedOption = i; _checked = false; }),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _selectedOption == i ? AppColors.accentSoft : AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _selectedOption == i ? AppColors.primary : AppColors.border),
                          ),
                          child: Text(lesson.quiz.options[i]),
                        ),
                      ),
                    )),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _selectedOption == null ? null : () => setState(() => _checked = true),
                      child: const Text('تحقق من الإجابة'),
                    ),
                    if (_checked) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isCorrect ? AppColors.successSoft : AppColors.errorSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${isCorrect ? 'إجابة صحيحة! +${lesson.xpReward} XP' : 'إجابة غير صحيحة.'}\n${lesson.quiz.explanation}',
                          style: TextStyle(color: isCorrect ? AppColors.success : AppColors.error, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
