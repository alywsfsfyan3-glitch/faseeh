import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/progress/progress_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import 'home_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('فصيح'),
        actions: [
          IconButton(
            tooltip: 'اختبر مستواك',
            icon: const Icon(Icons.quiz_outlined),
            onPressed: () => context.push('/placement-test'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'مرحباً بك يا طالب العلم',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 4),
            const Text(
              'واصل رحلتك اليوم لتتقن النحو والإعراب خطوة بخطوة.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'المستوى الأول: الأساسيات',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Text(
                        '${(progress.progressPercent * 100).round()}%',
                        style: TextStyle(color: AppColors.accent, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'أقسام الكلام: الاسم والفعل والحرف',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress.progressPercent,
                      minHeight: 8,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.primary,
                    ),
                    onPressed: () => context.go('/lessons'),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('متابعة آخر درس'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: StatCard(icon: Icons.bolt_rounded, value: '${progress.xp} XP', label: 'النقاط', color: AppColors.accent, valueDirection: TextDirection.ltr)),
                SizedBox(width: 10),
                Expanded(child: StatCard(icon: Icons.local_fire_department_rounded, value: '${progress.streakDays} أيام', label: 'السلسلة', color: AppColors.warning)),
                SizedBox(width: 10),
                Expanded(child: StatCard(icon: Icons.emoji_events_rounded, value: '${progress.badgesCount}', label: 'الإنجازات', color: AppColors.success)),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => context.push('/daily-challenge'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.track_changes_rounded, color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('التحدي اليومي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                            Text('أجب عن 5 أسئلة إعراب واربح 50 نقطة', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('الأقسام الرئيسية', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                ShortcutCard(icon: Icons.menu_book_rounded, title: 'تعلّم العربية', subtitle: 'من الصفر إلى البلاغة', onTap: () => context.go('/lessons')),
                ShortcutCard(icon: Icons.spellcheck_rounded, title: 'الإعراب التفاعلي', subtitle: 'درّب نفسك يومياً', onTap: () => context.go('/irab')),
                ShortcutCard(icon: Icons.auto_awesome_rounded, title: 'المساعد الذكي', subtitle: 'اسأل عن أي قاعدة', onTap: () => context.go('/ai-tutor')),
                ShortcutCard(icon: Icons.quiz_rounded, title: 'اختبر مستواك', subtitle: 'حدّد مسارك التعليمي', onTap: () => context.push('/placement-test')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
