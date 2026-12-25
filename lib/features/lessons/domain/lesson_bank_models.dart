class BankLessonExample {
  final String phrase;
  final String label;
  final String note;
  const BankLessonExample({required this.phrase, required this.label, required this.note});
}

class BankSolvedExample {
  final String sentence;
  final String breakdown;
  const BankSolvedExample({required this.sentence, required this.breakdown});
}

class BankLessonQuiz {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  const BankLessonQuiz({required this.question, required this.options, required this.correctIndex, required this.explanation});
}

class BankLesson {
  final String id;
  final int level;
  final int order;
  final String title;
  final String subtitle;
  final String summary;
  final List<BankLessonExample> examples;
  final List<BankSolvedExample> solvedExamples;
  final List<BankLessonQuiz> quizzes;
  final int xpReward;

  const BankLesson({
    required this.id,
    required this.level,
    required this.order,
    required this.title,
    required this.subtitle,
    required this.summary,
    required this.examples,
    required this.solvedExamples,
    required this.quizzes,
    required this.xpReward,
  });
}
