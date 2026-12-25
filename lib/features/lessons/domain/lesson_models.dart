/// مثال توضيحي أو مثال محلول داخل الدرس
class LessonExample {
  final String sentence;
  final String explanation;

  const LessonExample({
    required this.sentence,
    required this.explanation,
  });
}

/// سؤال اختبار قصير داخل الدرس
class LessonQuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const LessonQuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

/// درس واحد متكامل (شرح + أمثلة + أمثلة محلولة + اختبار قصير)
class Lesson {
  final String id;
  final String title;
  final String summary;
  final String content;
  final List<LessonExample> examples;
  final List<LessonExample> solvedExamples;
  final LessonQuizQuestion quiz;
  final int xpReward;

  const Lesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.examples,
    required this.solvedExamples,
    required this.quiz,
    this.xpReward = 20,
  });
}

/// مستوى تعليمي يضم مجموعة دروس
class CourseLevel {
  final String id;
  final String title;
  final String subtitle;
  final bool isUnlocked;
  final List<Lesson> lessons;

  const CourseLevel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.isUnlocked,
    required this.lessons,
  });
}
