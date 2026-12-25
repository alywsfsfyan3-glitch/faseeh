import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/progress/progress_provider.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/irab_guide_models.dart';

class IrabTopicDetailScreen extends ConsumerStatefulWidget {
  final IrabTopic topic;
  const IrabTopicDetailScreen({super.key, required this.topic});

  @override
  ConsumerState<IrabTopicDetailScreen> createState() => _IrabTopicDetailScreenState();
}

class _IrabTopicDetailScreenState extends ConsumerState<IrabTopicDetailScreen> {
  int _qIndex = 0;
  int _score = 0;
  int? _selected;
  bool _finished = false;

  void _pick(int idx) {
    if (_selected != null) return;
    final ok = idx == widget.topic.quiz[_qIndex].correctIndex;
    setState(() {
      _selected = idx;
      if (ok) _score++;
    });
  }

  void _next() {
    if (_qIndex + 1 >= widget.topic.quiz.length) {
      setState(() => _finished = true); if (_score >= (widget.topic.quizzes.length * 0.6).ceil()) { ref.read(progressProvider.notifier).markTopicMastered(widget.topic.id, 40); }
    } else {
      setState(() {
        _qIndex++;
        _selected = null;
      });
    }
  }

  void _restart() => setState(() {
        _qIndex = 0;
        _score = 0;
        _selected = null;
        _finished = false;
      });

  @override
  Widget build(BuildContext context) {
    final t = widget.topic;
    return Scaffold(
      appBar: AppBar(title: Text(t.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _heroCard(t),
          const SizedBox(height: 12),
          _tipCard(t.quickTip),
          const SizedBox(height: 20),
          const Text('حالات الإعراب والبناء', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...t.cases.map(_caseCard),
          const SizedBox(height: 20),
          Text('اختبر نفسك في ${t.title} (${t.quiz.length} سؤالاً)',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (t.quiz.isNotEmpty) _quizSection(t.quiz),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _heroCard(IrabTopic t) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.category, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(t.title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(t.definition, style: const TextStyle(color: Colors.white, height: 1.6, fontSize: 15)),
        ]),
      );

  Widget _tipCard(String tip) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.accent),
        ),
        child: Text('قاعدة ذهبية: $tip',
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, height: 1.5)),
      );

  Widget _caseCard(IrabCase c) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c.caseTitle, style: const TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('متى؟ ${c.when}'),
          const SizedBox(height: 4),
          Text('ليش؟ ${c.why}', style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text('العلامة: ${c.sign}', style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('مثال: ${c.example}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 4),
              Text(c.parsing, style: const TextStyle(color: AppColors.primary, fontSize: 13)),
            ]),
          ),
        ]),
      );

  Widget _quizSection(List<IrabTopicQuiz> quiz) {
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
        Text('سؤال ${_qIndex + 1} من ${quiz.length} • الدرجة: $_score',
            style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Text(q.question, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.5)),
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
