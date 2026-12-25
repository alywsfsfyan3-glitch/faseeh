import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/progress/progress_provider.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_normalizer.dart';
import '../data/irab_data.dart';
import '../data/irab_repository.dart';
import '../domain/irab_models.dart';

class IrabScreen extends ConsumerStatefulWidget {
  const IrabScreen({super.key});

  @override
  ConsumerState<IrabScreen> createState() => _IrabScreenState();
}

class _IrabScreenState extends ConsumerState<IrabScreen> {
  List<IrabQuestion> _allQuestions = kIrabQuestions;
  IrabDifficulty? _filter;
  int _index = 0;
  int _xp = 0;
  int _solved = 0;
  bool _answered = false;
  bool _isCorrect = false;
  String? _selectedOption;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    IrabRepository.loadBank(shuffle: true).then((items) {
      if (mounted) setState(() { _allQuestions = items; _index = 0; });
    });
  }

  List<IrabQuestion> get _questions => _filter == null
      ? _allQuestions
      : _allQuestions.where((q) => q.difficulty == _filter).toList();

  IrabQuestion get _current => _questions[_index % _questions.length];

  void _setFilter(IrabDifficulty? level) {
    setState(() {
      _filter = level;
      _index = 0;
      _resetQuestion();
    });
  }

  void _resetQuestion() {
    _answered = false;
    _isCorrect = false;
    _selectedOption = null;
    _controller.clear();
  }

  void _checkChoice(String option) {
    if (_answered) return;
    final ok = option == _current.correctAnswer;
    setState(() {
      _selectedOption = option;
      _answered = true;
      _isCorrect = ok;
      if (ok) {
        _xp += _current.xpReward; ref.read(progressProvider.notifier).recordCorrectIrab(_current.id, _current.xpReward);
        _solved++;
      }
    });
  }

  void _checkText() {
    if (_answered || _controller.text.trim().isEmpty) return;
    final accepted = [_current.correctAnswer, ..._current.acceptedAnswers];
    final ok = ArabicNormalizer.matchesAny(_controller.text, accepted);
    setState(() {
      _answered = true;
      _isCorrect = ok;
      if (ok) {
        _xp += _current.xpReward; ref.read(progressProvider.notifier).recordCorrectIrab(_current.id, _current.xpReward);
        _solved++;
      }
    });
  }

  void _next() => setState(() {
    _index = (_index + 1) % _questions.length;
    _resetQuestion();
  });

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _current;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعراب التفاعلي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _badge('XP $_xp', AppColors.accentSoft, AppColors.primary),
              const SizedBox(width: 8),
              _badge('صحيح: $_solved', Colors.green.shade50, AppColors.success),
              const Spacer(),
              Text('سؤال ${(_index % _questions.length) + 1} من ${_questions.length}',
                  style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _chip('الكل', null),
              ...IrabDifficulty.values.map((d) => _chip(d.label, d)),
            ],
          ),
          const SizedBox(height: 16),
          _sentenceCard(q),
          const SizedBox(height: 16),
          if (q.type == IrabQuestionType.multipleChoice)
            ...q.options.map((opt) => _optionTile(opt, q))
          else
            _freeTextBox(),
          if (_answered) ...[
            const SizedBox(height: 16),
            _feedbackCard(q),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _next,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('السؤال التالي'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _badge(String text, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 13)),
      );

  Widget _chip(String label, IrabDifficulty? level) => ChoiceChip(
        label: Text(label),
        selected: _filter == level,
        onSelected: (_) => _setFilter(level),
      );

  Widget _sentenceCard(IrabQuestion q) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _badge('${q.difficulty.label} • ${q.xpReward}+ نقطة', AppColors.primaryLight, AppColors.accent),
            const SizedBox(height: 14),
            Text(q.sentence,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, height: 1.6)),
            const SizedBox(height: 10),
            Text('أعرب كلمة: «${q.targetWord}»',
                style: const TextStyle(color: AppColors.accent, fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      );

  Widget _optionTile(String opt, IrabQuestion q) {
    Color bg = AppColors.surface;
    Color border = AppColors.border;
    if (_answered && opt == q.correctAnswer) {
      bg = Colors.green.shade50;
      border = AppColors.success;
    } else if (_answered && opt == _selectedOption && !_isCorrect) {
      bg = Colors.red.shade50;
      border = AppColors.error;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => _checkChoice(opt),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.4),
          ),
          child: Text(opt, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _freeTextBox() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            enabled: !_answered,
            decoration: InputDecoration(
              hintText: 'اكتب إعراب الكلمة هنا...',
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onSubmitted: (_) => _checkText(),
          ),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: _answered ? null : _checkText, child: const Text('تحقق من الإعراب')),
        ],
      );

  Widget _feedbackCard(IrabQuestion q) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _isCorrect ? Colors.green.shade50 : Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _isCorrect ? AppColors.success : AppColors.error),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isCorrect ? 'إعراب صحيح! أحسنت (+${q.xpReward} XP)' : 'الإجابة غير دقيقة',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: _isCorrect ? AppColors.success : AppColors.error,
              ),
            ),
            const SizedBox(height: 8),
            Text('الإعراب الصحيح: ${q.correctAnswer}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('القاعدة: ${q.ruleTitle}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(q.explanation),
            if (q.alternativeNote != null) ...[
              const SizedBox(height: 8),
              Text('ملاحظة: ${q.alternativeNote}', style: const TextStyle(color: AppColors.warning, fontSize: 13)),
            ],
          ],
        ),
      );
}
