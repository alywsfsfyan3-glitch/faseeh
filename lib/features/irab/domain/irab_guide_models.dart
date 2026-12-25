class IrabCase {
  final String caseTitle;
  final String when;
  final String why;
  final String sign;
  final String example;
  final String parsing;

  const IrabCase({
    required this.caseTitle,
    required this.when,
    required this.why,
    required this.sign,
    required this.example,
    required this.parsing,
  });
}

class IrabTopicQuiz {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const IrabTopicQuiz({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class IrabTopic {
  final String id;
  final String title;
  final String category;
  final String subtitle;
  final String definition;
  final String quickTip;
  final List<IrabCase> cases;
  final List<IrabTopicQuiz> quiz;

  const IrabTopic({
    required this.id,
    required this.title,
    required this.category,
    required this.subtitle,
    required this.definition,
    required this.quickTip,
    required this.cases,
    required this.quiz,
  });
}
