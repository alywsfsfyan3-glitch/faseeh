import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/progress/progress_provider.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/lesson_bank_models.dart';

class LessonBankDetailScreen extends ConsumerStatefulWidget {
  final BankLesson lesson;
  const LessonBankDetailScreen({super.key, required this.lesson});

  @override
  ConsumerState<LessonBankDetailScreen> createState() => _LessonBankDetailScreenState();
}

class _LessonBankDetailScreenState extends ConsumerState<LessonBankDetailScreen> {
  int _qIndex = 0;
  int _score = 0;
  int? _selected;
  bool _finished = false;

  void _pick(int i) {
    if (_selected != null) return;
    final ok = i == widget.lesson.quizzes[_qIndex].correctIndex;
    setState(() {
      _selected = i;
      if (ok) _score++;
    });
  }

  void _next() => setState(() {
        if (_qIndex + 1 >= widget.lesson.quizzes.length) {
          _finished = true; if (_score >= (widget.lesson.quizzes.length * 0.6).ceil()) { ref.read(progressProvider.notifier).markLessonCompleted(widget.lesson.id, widget.lesson.xpReward); }
        } else {
          _qIndex++;
          _selected = null;
        }
      });

  void _restart() => setState(() {
        _qIndex = 0;
        _score = 0;
        _selected = null;
        _finished = false;
      });

  @override
  Widget build(BuildContext context) {
    final l = widget.lesson;
    return Scaffold(
      appBar: AppBar(title: Text(l.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('المستوى ${l.level} • الدرس ${l.order} • ${l.xpReward}+ نقطة',
                  style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(l.title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(l.summary, style: const TextStyle(color: Colors.white, height: 1.6, fontSize: 15)),
            ]),
          ),
          const SizedBox(height: 18),
          Text('الأمثلة (${l.examples.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...l.examples.map((e) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${e.phrase}  •  ${e.label}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(e.note, style: const TextStyle(color: AppColors.textSecondary)),
                ]),
              )),
          const SizedBox(height: 14),
          Text('أمثلة محلولة (${l.solvedExamples.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...l.solvedExamples.map((s) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.sentence, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(s.breakdown, style: const TextStyle(color: AppColors.primary)),
                ]),
              )),
          const SizedBox(height: 18),
          Text('اختبر نفسك (${l.quizzes.length} أسئلة)', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (l.quizzes.isNotEmpty) _quizCard(l.quizzes),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _quizCard(List<BankLessonQuiz> quiz) {
    if (_finished) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.success)),
        child: Column(children: [
          Text('أحسنت! نتيجتك: $_score من ${quiz.length}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.success)),
          const SizedBox(height: 12),
          ElevatedButton.icon(onPressed: _restart, icon: const Icon(Icons.refresh_rounded), label: const Text('إعادة الاختبار')),
        ]),
      );
    }
    final q = quiz[_qIndex];
    final answered = _selected != null;
    final ok = answered && _selected == q.correctIndex;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('سؤال ${_qIndex + 1} من ${quiz.length} • الدرجة: $_score', style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(q.question, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...List.generate(q.options.length, (i) {
          Color bg = AppColors.background;
          Color bd = AppColors.border;
          if (answered && i == q.correctIndex) { bg = Colors.green.shade50; bd = AppColors.success; }
          else if (answered && i == _selected) { bg = Colors.red.shade50; bd = AppColors.error; }
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () => _pick(i),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: bd)),
                child: Text(q.options[i], style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          );
        }),
        if (answered) ...[
          const SizedBox(height: 8),
          Text(ok ? 'صحيح! ${q.explanation}' : 'انتبه: ${q.explanation}',
              style: TextStyle(color: ok ? AppColors.success : AppColors.error, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: _next, child: Text(_qIndex + 1 >= quiz.length ? 'عرض النتيجة' : 'السؤال التالي')),
        ],
      ]),
    );
  }
}
