import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/progress/progress_provider.dart';
import '../../../core/theme/app_colors.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider);
    final pct = (p.progressPercent * 100).round();
    return Scaffold(
      appBar: AppBar(title: const Text('الملف الشخصي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _headerCard(p.levelTitle, p.progressPercent, pct),
          const SizedBox(height: 16),
          _statsCard(p.xp, p.completedLessons.length, p.masteredTopics.length, p.streakDays, p.badgesCount),
          const SizedBox(height: 24),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text(
                'تطبيق فصيح • تطوير سفيان اليوسف',
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text('الإصدار 1.0.0', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _headerCard(String level, double progress, int pct) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 34,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person_rounded, size: 38, color: Colors.white),
            ),
            const SizedBox(height: 12),
            const Text('طالب العلم', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(level, style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.accentSoft,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 6),
            Text('نسبة التقدم: $pct%', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      );

  Widget _statsCard(int xp, int lessons, int topics, int streak, int badges) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            _row(Icons.bolt_rounded, AppColors.accent, 'النقاط المكتسبة', '$xp XP', ltr: true),
            const Divider(height: 1),
            _row(Icons.local_fire_department_rounded, AppColors.warning, 'سلسلة الأيام', '$streak يوم'),
            const Divider(height: 1),
            _row(Icons.menu_book_rounded, AppColors.primary, 'الدروس المكتملة', '$lessons درس'),
            const Divider(height: 1),
            _row(Icons.school_rounded, AppColors.primary, 'مواضيع الإعراب المتقَنة', '$topics موضوع'),
            const Divider(height: 1),
            _row(Icons.emoji_events_rounded, AppColors.success, 'الشارات والإنجازات', '$badges شارات'),
          ],
        ),
      );

  Widget _row(IconData icon, Color color, String title, String value, {bool ltr = false}) => ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Text(value,
            textDirection: ltr ? TextDirection.ltr : null,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      );
}
