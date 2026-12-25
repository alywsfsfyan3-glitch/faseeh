import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/lessons/presentation/lesson_detail_screen.dart';
import '../../features/lessons/presentation/lessons_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../widgets/main_shell.dart';
import '../widgets/placeholder_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (c, s) => const HomeScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/lessons', builder: (c, s) => const LessonsScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/irab', builder: (c, s) => const PlaceholderScreen(title: 'الإعراب التفاعلي', subtitle: 'تمارين إعراب متدرجة مع شرح القاعدة.', icon: Icons.spellcheck_rounded))]),
        StatefulShellBranch(routes: [GoRoute(path: '/ai-tutor', builder: (c, s) => const PlaceholderScreen(title: 'المساعد الذكي', subtitle: 'مدعوم بـ Gemini API عبر خادم آمن.', icon: Icons.auto_awesome_rounded))]),
        StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen())]),
      ],
    ),
    GoRoute(
      path: '/lessons/:id',
      builder: (c, s) => LessonDetailScreen(lessonId: s.pathParameters['id']!),
    ),
    GoRoute(path: '/daily-challenge', builder: (c, s) => const PlaceholderScreen(title: 'التحدي اليومي', subtitle: 'أسئلة يومية قصيرة لرفع XP.', icon: Icons.track_changes_rounded)),
    GoRoute(path: '/placement-test', builder: (c, s) => const PlaceholderScreen(title: 'اختبر مستواك', subtitle: 'اختبار سريع لتحديد مسارك.', icon: Icons.quiz_rounded)),
  ],
);
