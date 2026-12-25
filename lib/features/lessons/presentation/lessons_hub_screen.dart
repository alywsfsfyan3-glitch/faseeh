import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/lesson_bank_repository.dart';
import '../domain/lesson_bank_models.dart';
import 'lesson_bank_detail_screen.dart';

class LessonsHubScreen extends StatefulWidget {
  const LessonsHubScreen({super.key});

  @override
  State<LessonsHubScreen> createState() => _LessonsHubScreenState();
}

class _LessonsHubScreenState extends State<LessonsHubScreen> {
  List<BankLesson> _lessons = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    LessonBankRepository.loadLevel1().then((items) {
      if (mounted) {
        setState(() {
          _lessons = items;
          _loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الدروس')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('المستوى الأول: الأساسيات', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('5 دروس كاملة • 26 مثالاً • 15 مثالاً محلولاً • 25 سؤال اختبار',
                  style: TextStyle(color: AppColors.accent, fontSize: 13)),
            ]),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else
            ..._lessons.map((l) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.accentSoft,
                      child: Text('${l.order}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(l.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${l.subtitle}\n${l.examples.length} أمثلة • ${l.quizzes.length} أسئلة • ${l.xpReward}+ نقطة'),
                    isThreeLine: true,
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => LessonBankDetailScreen(lesson: l)),
                    ),
                  ),
                )),
          const SizedBox(height: 12),
          const _LockedLevelTile(title: 'المستوى الثاني: أساسيات النحو', subtitle: 'قريباً — يمكنك تعلّمه الآن من قسم الإعراب'),
          const _LockedLevelTile(title: 'المستوى الثالث: النحو المتقدم', subtitle: 'قريباً'),
          const _LockedLevelTile(title: 'المستوى الرابع: الصرف والبلاغة', subtitle: 'قريباً'),
        ],
      ),
    );
  }
}

class _LockedLevelTile extends StatelessWidget {
  final String title;
  final String subtitle;
  const _LockedLevelTile({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        child: ListTile(
          leading: const Icon(Icons.lock_outline_rounded, color: AppColors.textSecondary),
          title: Text(title, style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        ),
      );
}
