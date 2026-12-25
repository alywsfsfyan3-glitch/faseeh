import '../domain/lesson_models.dart';

const List<CourseLevel> faseehLevels = [
  CourseLevel(
    id: 'level_1',
    title: 'المستوى الأول: الأساسيات',
    subtitle: 'مدخلك الصحيح لفهم الكلمة العربية من الصفر',
    isUnlocked: true,
    lessons: [
      Lesson(
        id: 'l1_parts_of_speech',
        title: 'أقسام الكلام: الاسم والفعل والحرف',
        summary: 'تعلّم كيف تميّز بين الاسم والفعل والحرف.',
        content: 'تنقسم الكلمة في العربية إلى ثلاثة أقسام:\n'
            '• الاسم: يدل على إنسان أو شيء أو معنى، ولا يرتبط بزمن.\n'
            '• الفعل: يدل على حدث مرتبط بزمن (قرأَ، يكتبُ، ادرسْ).\n'
            '• الحرف: لا يظهر معناه كاملاً إلا مع غيره (في، إلى، مِن).',
        examples: [
          LessonExample(sentence: 'قرأَ الطالبُ الكتابَ في المكتبةِ', explanation: 'قرأَ: فعل • الطالبُ والكتابُ: أسماء • في: حرف جر.'),
          LessonExample(sentence: 'العلمُ نورٌ يهدي العقولَ', explanation: 'العلمُ ونورٌ: أسماء • يهدي: فعل.'),
        ],
        solvedExamples: [
          LessonExample(sentence: 'الطالبُ', explanation: 'اسم؛ لأنه يقبل «ال» التعريف والتنوين.'),
        ],
        quiz: LessonQuizQuestion(
          question: 'ما نوع كلمة «في» في: جلسْتُ في الصفِّ؟',
          options: ['اسم', 'فعل', 'حرف', 'صفة'],
          correctIndex: 2,
          explanation: '«في» حرف جر لأن معناه لا يكتمل إلا بالاسم بعده.',
        ),
        xpReward: 20,
      ),
    ],
  ),
  CourseLevel(id: 'level_2', title: 'المستوى الثاني: أساسيات النحو', subtitle: 'المبتدأ والخبر والفاعل والنواسخ', isUnlocked: false, lessons: []),
  CourseLevel(id: 'level_3', title: 'المستوى الثالث: النحو المتقدم', subtitle: 'التوابع والاستثناء وإعراب الجمل', isUnlocked: false, lessons: []),
  CourseLevel(id: 'level_4', title: 'المستوى الرابع: الصرف والبلاغة', subtitle: 'المشتقات والبيان والمعاني والبديع', isUnlocked: false, lessons: []),
];

Lesson? findLessonById(String id) {
  for (final level in faseehLevels) {
    for (final lesson in level.lessons) {
      if (lesson.id == id) return lesson;
    }
  }
  return null;
}
