import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../irab/data/irab_repository.dart';
import '../../irab/domain/irab_models.dart';

class PlacementTestScreen extends StatefulWidget {
  const PlacementTestScreen({super.key});
  @override
  State<PlacementTestScreen> createState() => _PlacementTestScreenState();
}

class _PlacementTestScreenState extends State<PlacementTestScreen> {
  List<IrabQuestion> _pool = [];
  List<IrabQuestion> _quiz = [];
  bool _loading = true, _started = false, _done = false;
  int _idx = 0, _score = 0;
  String? _selected;

  @override
  void initState() {
    super.initState();
    IrabRepository.loadBank().then((list) {
      if (!mounted) return;
      setState(() {
        _pool = list.where((q) => q.options.isNotEmpty).toList();
        _loading = false;
      });
    });
  }
  void _start(int count) {
    final e = _pool.where((q) => q.difficulty == IrabDifficulty.easy).toList()..shuffle();
    final m = _pool.where((q) => q.difficulty == IrabDifficulty.medium).toList()..shuffle();
    final h = _pool.where((q) => q.difficulty == IrabDifficulty.hard).toList()..shuffle();
    final nE = (count * 0.4).round(), nM = (count * 0.4).round(), nH = count - nE - nM;
    final picked = [...e.take(nE), ...m.take(nM), ...h.take(nH)];
    picked.shuffle();
    setState(() { _quiz = picked; _started = true; _done = false; _idx = 0; _score = 0; _selected = null; });
  }

  String _recLevel() {
    final p = _quiz.isEmpty ? 0 : (_score * 100 / _quiz.length).round();
    if (p >= 85) return 'المستوى 4 — التمكن والإعراب المتقدم';
    if (p >= 70) return 'المستوى 3 — الأساليب والنواسخ';
    if (p >= 40) return 'المستوى 2 — الجمل والتوابع';
    return 'المستوى 1 — الأساسيات';
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('اختبر مستواك'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : !_started
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.quiz_rounded, size: 64, color: AppColors.primary),
                    const SizedBox(height: 16),
                    const Text('اختر نوع الاختبار', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('يسحب عشوائيًا من ${_pool.length} سؤالاً متدرج الصعوبة', style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 24),
                    SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => _start(10), child: const Text('اختبار سريع (10 أسئلة)'))),
                    const SizedBox(height: 12),
                    SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => _start(25), child: const Text('اختبار شامل (25 سؤالاً)'))),
                  ]),
                )
              : _done
                  ? Center(child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.emoji_events_rounded, size: 64, color: AppColors.success),
                        const SizedBox(height: 12),
                        Text('نتيجتك: $_score من ${_quiz.length}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Text('المسار المقترح:\n${_recLevel()}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: AppColors.primary, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 24),
                        ElevatedButton(onPressed: () => setState(() => _started = false), child: const Text('إعادة الاختبار بأسئلة جديدة')),
                      ]),
                    ))
                  : _buildQuestion(),
    );
  }

  Widget _buildQuestion() {
    final q = _quiz[_idx];
    final answered = _selected != null;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('سؤال ${_idx + 1} من ${_quiz.length} • ${q.difficulty.label}', style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(q.sentence, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('أعرب كلمة: (${q.targetWord})', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
      ]))),
      const SizedBox(height: 12),
      ...q.options.map((opt) {
        Color? bg;
        if (answered && opt == q.correctAnswer) bg = Colors.green.shade50;
        if (answered && opt == _selected && opt != q.correctAnswer) bg = Colors.red.shade50;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(backgroundColor: bg, padding: const EdgeInsets.all(14)),
            onPressed: answered ? null : () => setState(() { _selected = opt; if (opt == q.correctAnswer) _score++; }),
            child: Align(alignment: Alignment.centerRight, child: Text(opt)),
          ),
        );
      }),
      if (answered) ...[
        const SizedBox(height: 8),
        Text(q.explanation, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => setState(() { if (_idx + 1 >= _quiz.length) { _done = true; } else { _idx++; _selected = null; } }),
          child: Text(_idx + 1 >= _quiz.length ? 'عرض النتيجة' : 'السؤال التالي'),
        ),
      ],
    ]);
  }
}
