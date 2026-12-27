import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../irab/data/irab_repository.dart';
import '../../irab/domain/irab_models.dart';

class AiTutorScreen extends StatefulWidget {
  const AiTutorScreen({super.key});
  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, String>> _msgs = [];
  List<Map<String, dynamic>> _topics = [];
  List<IrabQuestion> _bank = [];
  static const _chips = ['الفاعل', 'المبتدأ والخبر', 'المفعول به', 'كان وأخواتها', 'إنّ وأخواتها', 'الفعل المضارع', 'المضاف إليه'];
  @override
  void initState() {
    super.initState();
    _msgs.add({'role': 'bot', 'text': 'أهلاً بك في مساعد فصيح الذكي!\nاكتب اسم أي قاعدة أو كلمة (مثل: الفاعل، كان وأخواتها، المضارع) وسأشرحها لك من بنوك التطبيق الموثّقة.\n(وضع أوفلاين سريع • جاهز للربط بالذكاء الحي لاحقًا)'});
    _load();
  }

  Future<void> _load() async {
    final bank = await IrabRepository.loadBank();
    List<Map<String, dynamic>> topics = [];
    try {
      final raw = await rootBundle.loadString('assets/data/irab_guide_bank.json');
      final decoded = jsonDecode(raw);
      final list = decoded is List ? decoded : (decoded['topics'] ?? []);
      topics = List<Map<String, dynamic>>.from((list as List).map((e) => Map<String, dynamic>.from(e as Map)));
    } catch (_) {}
    if (!mounted) return;
    setState(() { _bank = bank; _topics = topics; });
  }

  String _norm(String s) => s
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp(r'[إأآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim()
      .toLowerCase();
  void _send([String? preset]) {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    final q = _norm(text);
    final buf = StringBuffer();
    final hitTopics = _topics.where((t) {
      final hay = _norm('${t['title']} ${t['subtitle']} ${t['category']} ${t['definition']}');
      return hay.contains(q) || q.contains(_norm('${t['title']}'));
    }).take(1).toList();
    if (hitTopics.isNotEmpty) {
      final t = hitTopics.first;
      buf.writeln('القاعدة: ${t['title']}');
      buf.writeln('${t['definition']}');
      buf.writeln('\nالقاعدة الذهبية: ${t['quickTip']}');
      final cases = (t['cases'] as List?) ?? [];
      if (cases.isNotEmpty) {
        final c = Map<String, dynamic>.from(cases.first as Map);
        buf.writeln('\nحالة: ${c['caseTitle']}');
        buf.writeln('متى؟ ${c['when']}');
        buf.writeln('العلامة: ${c['sign']}');
        buf.writeln('مثال: ${c['example']}\nالإعراب: ${c['parsing']}');
      }
    }
    final hits = _bank.where((item) {
      final hay = _norm('${item.ruleTitle} ${item.targetWord} ${item.sentence} ${item.correctAnswer}');
      return hay.contains(q);
    }).take(2).toList();
    if (hits.isNotEmpty) {
      if (buf.isNotEmpty) buf.writeln('\n— أمثلة تدريبية —');
      for (final h in hits) {
        buf.writeln('\n• الجملة: ${h.sentence}');
        buf.writeln('  كلمة (${h.targetWord}): ${h.correctAnswer}');
        if (h.alternativeNote != null && h.alternativeNote!.isNotEmpty) {
          buf.writeln('  تنبيه: ${h.alternativeNote}');
        }
      }
    }
    final reply = buf.isEmpty
        ? 'ما لقيت مطابقة مباشرة لـ «$text» في البنك المحلي.\nجرّب كلمة أبسط مثل: الفاعل، المبتدأ، المفعول به، كان، إنّ، المضارع، المضاف إليه.\n(الإعراب الحر لأي جملة جديدة بيُضاف مع خادم الذكاء الحي لاحقًا).'
        : buf.toString().trim();
    setState(() {
      _msgs.add({'role': 'user', 'text': text});
      _msgs.add({'role': 'bot', 'text': reply});
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('المساعد الذكي'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: _chips.map((c) => Padding(
            padding: const EdgeInsets.only(left: 6),
            child: ActionChip(label: Text(c), onPressed: () => _send(c)),
          )).toList()),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(12),
            itemCount: _msgs.length,
            itemBuilder: (c, i) {
              final isUser = _msgs[i]['role'] == 'user';
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 320),
                  decoration: BoxDecoration(
                    color: isUser ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: isUser ? null : Border.all(color: AppColors.border),
                  ),
                  child: Text(_msgs[i]['text'] ?? '', style: TextStyle(color: isUser ? Colors.white : Colors.black87, height: 1.5)),
                ),
              );
            },
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            Expanded(child: TextField(controller: _ctrl, decoration: const InputDecoration(hintText: 'اسأل عن قاعدة أو كلمة...', border: OutlineInputBorder()), onSubmitted: (_) => _send())),
            const SizedBox(width: 8),
            IconButton(icon: const Icon(Icons.send_rounded, color: AppColors.primary), onPressed: () => _send()),
          ]),
        ),
      ]),
    );
  }
}
