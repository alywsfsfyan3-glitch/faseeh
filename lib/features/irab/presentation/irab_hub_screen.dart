import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/irab_guide_repository.dart';
import '../domain/irab_guide_models.dart';
import 'irab_screen.dart';
import 'irab_topic_detail_screen.dart';

class IrabHubScreen extends StatefulWidget {
  const IrabHubScreen({super.key});

  @override
  State<IrabHubScreen> createState() => _IrabHubScreenState();
}

class _IrabHubScreenState extends State<IrabHubScreen> {
  List<IrabTopic> _topics = const [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    IrabGuideRepository.loadTopics().then((items) {
      if (mounted) {
        setState(() {
          _topics = items;
          _loading = false;
        });
      }
    });
  }

  List<IrabTopic> get _filtered => _query.trim().isEmpty
      ? _topics
      : _topics
          .where((t) =>
              t.title.contains(_query.trim()) ||
              t.category.contains(_query.trim()))
          .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعراب والنحو')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const IrabScreen()),
            ),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
              child: const Row(
                children: [
                  Icon(Icons.bolt_rounded, color: AppColors.accent, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('تدريب شامل (200 سؤال)', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('أسئلة عشوائية: سهل • متوسط • متقدم', style: TextStyle(color: AppColors.accent, fontSize: 13)),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('تعلّم الإعراب (افهم القاعدة ثم اختبر نفسك)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'ابحث عن موضوع (مثلاً: الفعل الماضي)...',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else if (_filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('لا توجد مواضيع مطابقة حالياً.', textAlign: TextAlign.center),
            )
          else
            ..._filtered.map(_topicTile),
        ],
      ),
    );
  }

  Widget _topicTile(IrabTopic t) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        elevation: 0,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: CircleAvatar(
            backgroundColor: AppColors.accentSoft,
            child: const Icon(Icons.menu_book_rounded, color: AppColors.primary),
          ),
          title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${t.category} • ${t.cases.length} حالات • ${t.quiz.length} سؤالاً'),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => IrabTopicDetailScreen(topic: t)),
          ),
        ),
      );
}
