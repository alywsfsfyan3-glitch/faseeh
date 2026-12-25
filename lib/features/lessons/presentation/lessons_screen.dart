import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/lessons_data.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تعلّم اللغة العربية')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: faseehLevels.length,
        itemBuilder: (context, index) {
          final level = faseehLevels[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        level.isUnlocked ? Icons.menu_book_rounded : Icons.lock_outline_rounded,
                        color: level.isUnlocked ? AppColors.primary : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          level.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: level.isUnlocked ? AppColors.primary : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      if (!level.isUnlocked)
                        const Text('قريباً', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(level.subtitle, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  if (level.isUnlocked && level.lessons.isNotEmpty) ...[
                    const Divider(height: 20),
                    ...level.lessons.map(
                      (lesson) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.accentSoft,
                          child: Icon(Icons.play_arrow_rounded, color: AppColors.primary),
                        ),
                        title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(lesson.summary, style: const TextStyle(fontSize: 12)),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                        onTap: () => context.push('/lessons/${lesson.id}'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
