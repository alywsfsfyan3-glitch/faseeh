enum IrabDifficulty {
  easy('سهل'),
  medium('متوسط'),
  hard('متقدم');

  final String label;
  const IrabDifficulty(this.label);
}

enum IrabQuestionType { multipleChoice, freeText }

class IrabQuestion {
  final String id;
  final String sentence;
  final String targetWord;
  final IrabDifficulty difficulty;
  final IrabQuestionType type;
  final List<String> options;
  final String correctAnswer;
  final List<String> acceptedAnswers;
  final String ruleTitle;
  final String explanation;
  final String? alternativeNote;
  final int xpReward;

  const IrabQuestion({
    required this.id,
    required this.sentence,
    required this.targetWord,
    required this.difficulty,
    required this.type,
    this.options = const [],
    required this.correctAnswer,
    this.acceptedAnswers = const [],
    required this.ruleTitle,
    required this.explanation,
    this.alternativeNote,
    this.xpReward = 15,
  });
}
