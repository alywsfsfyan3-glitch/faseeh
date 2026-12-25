import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/home_screen.dart';
import '../widgets/main_shell.dart';
import '../widgets/placeholder_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/lessons',
              builder: (context, state) => const PlaceholderScreen(
                title: 'تعلّم اللغة العربية',
                subtitle: 'المستويات الأربعة من الأساسيات حتى الصرف والبلاغة.',
                icon: Icons.menu_book_rounded,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/irab',
              builder: (context, state) => const PlaceholderScreen(
                title: 'الإعراب التفاعلي',
                subtitle: 'تمارين إعراب متدرجة مع شرح القاعدة النحوية.',
                icon: Icons.spellcheck_rounded,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/ai-tutor',
              builder: (context, state) => const PlaceholderScreen(
                title: 'المساعد الذكي',
                subtitle: 'مدعوم بـ Gemini API عبر خادم آمن.',
                icon: Icons.auto_awesome_rounded,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const PlaceholderScreen(
                title: 'الملف الشخصي',
                subtitle: 'الإنجازات والتقدم وسجل الاختبارات.',
                icon: Icons.person_rounded,
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/daily-challenge',
      builder: (context, state) => const PlaceholderScreen(
        title: 'التحدي اليومي',
        subtitle: 'أسئلة يومية قصيرة لرفع نقاط XP والسلسلة.',
        icon: Icons.track_changes_rounded,
      ),
    ),
    GoRoute(
      path: '/placement-test',
      builder: (context, state) => const PlaceholderScreen(
        title: 'اختبر مستواك',
        subtitle: 'اختبار سريع لتحديد مسارك التعليمي المناسب.',
        icon: Icons.quiz_rounded,
      ),
    ),
  ],
);
