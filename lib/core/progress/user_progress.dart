class UserProgress {
  final int xp;
  final int streakDays;
  final String lastActiveDate;
  final Set<String> completedLessons;
  final Set<String> masteredTopics;
  final Set<String> wrongQuestionIds;
  final String lastDailyChallengeDate;
  final int correctAnswers;

  const UserProgress({
    this.xp = 0,
    this.streakDays = 0,
    this.lastActiveDate = '',
    this.completedLessons = const {},
    this.masteredTopics = const {},
    this.wrongQuestionIds = const {},
    this.lastDailyChallengeDate = '',
    this.correctAnswers = 0,
  });

  int get levelNumber => (xp ~/ 100) + 1;

  String get levelTitle {
    if (xp < 150) return 'المستوى الأول: الأساسيات';
    if (xp < 400) return 'المستوى الثاني: أساسيات النحو';
    if (xp < 800) return 'المستوى الثالث: النحو المتقدم';
    return 'المستوى الرابع: الصرف والبلاغة';
  }

  double get progressPercent => ((xp % 100) / 100).clamp(0.0, 1.0);

  int get badgesCount {
    var b = 0;
    if (xp >= 10) b++;
    if (completedLessons.isNotEmpty) b++;
    if (completedLessons.length >= 5) b++;
    if (masteredTopics.isNotEmpty) b++;
    if (streakDays >= 3) b++;
    if (correctAnswers >= 25) b++;
    return b;
  }

  static String todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  bool get didDailyToday => lastDailyChallengeDate == todayKey();

  UserProgress copyWith({
    int? xp,
    int? streakDays,
    String? lastActiveDate,
    Set<String>? completedLessons,
    Set<String>? masteredTopics,
    Set<String>? wrongQuestionIds,
    String? lastDailyChallengeDate,
    int? correctAnswers,
  }) => UserProgress(
        xp: xp ?? this.xp,
        streakDays: streakDays ?? this.streakDays,
        lastActiveDate: lastActiveDate ?? this.lastActiveDate,
        completedLessons: completedLessons ?? this.completedLessons,
        masteredTopics: masteredTopics ?? this.masteredTopics,
        wrongQuestionIds: wrongQuestionIds ?? this.wrongQuestionIds,
        lastDailyChallengeDate: lastDailyChallengeDate ?? this.lastDailyChallengeDate,
        correctAnswers: correctAnswers ?? this.correctAnswers,
      );
}
