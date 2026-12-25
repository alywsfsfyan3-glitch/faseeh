import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/progress/progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../irab/data/irab_repository.dart';
import '../../irab/domain/irab_models.dart';

class DailyChallengeScreen extends ConsumerStatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  ConsumerState<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends ConsumerState<DailyChallengeScreen> {
  List<IrabQuestion> _questions = const [];
  int _index = 0;
  int _score = 0;
  String? _picked;
  bool _loading = true;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    IrabRepository.loadBank(shuffle: true).then((all) {
      final mc = all.where((q) => q.type == IrabQuestionType.multipleChoice).take(5).toList();
      if (mounted) {
        setState(() {
          _questions = mc;
          _loading = false;
        });
      }
    });
  }

  void _choose(String opt) {
    if (_picked != null) return;
    final q = _questions[_index];
    final ok = opt == q.correctAnswer;
    setState(() {
      _picked = opt;
      if (ok) _score++;
    });
    if (ok) {
      ref.read(progressProvider.notifier).recordCorrectIrab(q.id, q.xpReward);
    } else {
      ref.read(progressProvider.notifier).recordWrongIrab(q.id);
    }
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      ref.read(progressProvider.notifier).completeDailyChallenge(50);
      setState(() => _finished = true);
    } else {
      setState(() {
        _index++;
        _picked = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('التحدي اليومي')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _finished || progress.didDailyToday
              ? _doneView(progress.streakDays)
              : _questionView(),
    );
  }

  Widget _doneView(int streak) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.success),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events_rounded, size: 52, color: AppColors.success),
                const SizedBox(height: 12),
                const Text('أنجزت تحدي اليوم!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.success)),
                const SizedBox(height: 8),
                Text('سلسلة الأيام الحالية: $streak يوم • مكافأة اليوم: 50+ نقطة',
                    textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      );

  Widget _questionView() {
    final q = _questions[_index];
    final answered = _picked != null;
    final ok = answered && _picked == q.correctAnswer;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('سؤال ${_index + 1} من ${_questions.length} • الصحيح: $_score',
            style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(q.sentence, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.5)),
            const SizedBox(height: 8),
            Text('أعرب كلمة: «${q.targetWord}»', style: const TextStyle(color: AppColors.accent, fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(height: 16),
        ...q.options.map((opt) {
          Color bg = AppColors.surface;
          Color bd = AppColors.border;
          if (answered && opt == q.correctAnswer) { bg = Colors.green.shade50; bd = AppColors.success; }
          else if (answered && opt == _picked) { bg = Colors.red.shade50; bd = AppColors.error; }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => _choose(opt),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: bd)),
                child: Text(opt, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          );
        }),
        if (answered) ...[
          const SizedBox(height: 8),
          Text(ok ? 'صحيح! ${q.explanation}' : 'الإجابة الصحيحة: ${q.correctAnswer}\n${q.explanation}',
              style: TextStyle(color: ok ? AppColors.success : AppColors.error, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _next, child: Text(_index + 1 >= _questions.length ? 'إنهاء التحدي (+50 نقطة)' : 'السؤال التالي')),
        ],
      ],
    );
  }
}
