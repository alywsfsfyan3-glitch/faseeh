import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_progress.dart';

final progressProvider =
    StateNotifierProvider<ProgressNotifier, UserProgress>((ref) {
  return ProgressNotifier();
});

class ProgressNotifier extends StateNotifier<UserProgress> {
  ProgressNotifier() : super(const UserProgress()) {
    _load();
  }

  static const _kXp = 'faseeh_xp';
  static const _kStreak = 'faseeh_streak';
  static const _kLastDay = 'faseeh_last_day';
  static const _kLessons = 'faseeh_lessons';
  static const _kTopics = 'faseeh_topics';
  static const _kWrong = 'faseeh_wrong';
  static const _kDaily = 'faseeh_daily';
  static const _kCorrect = 'faseeh_correct';

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = UserProgress(
      xp: p.getInt(_kXp) ?? 0,
      streakDays: p.getInt(_kStreak) ?? 0,
      lastActiveDate: p.getString(_kLastDay) ?? '',
      completedLessons: (p.getStringList(_kLessons) ?? const []).toSet(),
      masteredTopics: (p.getStringList(_kTopics) ?? const []).toSet(),
      wrongQuestionIds: (p.getStringList(_kWrong) ?? const []).toSet(),
      lastDailyChallengeDate: p.getString(_kDaily) ?? '',
      correctAnswers: p.getInt(_kCorrect) ?? 0,
    );
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kXp, state.xp);
    await p.setInt(_kStreak, state.streakDays);
    await p.setString(_kLastDay, state.lastActiveDate);
    await p.setStringList(_kLessons, state.completedLessons.toList());
    await p.setStringList(_kTopics, state.masteredTopics.toList());
    await p.setStringList(_kWrong, state.wrongQuestionIds.toList());
    await p.setString(_kDaily, state.lastDailyChallengeDate);
    await p.setInt(_kCorrect, state.correctAnswers);
  }

  int _nextStreak() {
    final today = UserProgress.todayKey();
    if (state.lastActiveDate == today) return state.streakDays == 0 ? 1 : state.streakDays;
    final y = DateTime.now().subtract(const Duration(days: 1));
    final yKey = '${y.year}-${y.month.toString().padLeft(2, '0')}-${y.day.toString().padLeft(2, '0')}';
    return state.lastActiveDate == yKey ? state.streakDays + 1 : 1;
  }

  Future<void> recordCorrectIrab(String qId, int xpReward) async {
    final wrong = Set<String>.from(state.wrongQuestionIds)..remove(qId);
    state = state.copyWith(
      xp: state.xp + xpReward,
      streakDays: _nextStreak(),
      lastActiveDate: UserProgress.todayKey(),
      correctAnswers: state.correctAnswers + 1,
      wrongQuestionIds: wrong,
    );
    await _save();
  }

  Future<void> recordWrongIrab(String qId) async {
    final wrong = Set<String>.from(state.wrongQuestionIds)..add(qId);
    state = state.copyWith(wrongQuestionIds: wrong);
    await _save();
  }

  Future<void> markLessonCompleted(String lessonId, int xpReward) async {
    final isNew = !state.completedLessons.contains(lessonId);
    final lessons = Set<String>.from(state.completedLessons)..add(lessonId);
    state = state.copyWith(
      xp: state.xp + (isNew ? xpReward : 0),
      streakDays: _nextStreak(),
      lastActiveDate: UserProgress.todayKey(),
      completedLessons: lessons,
    );
    await _save();
  }

  Future<void> markTopicMastered(String topicId, int xpReward) async {
    final isNew = !state.masteredTopics.contains(topicId);
    final topics = Set<String>.from(state.masteredTopics)..add(topicId);
    state = state.copyWith(
      xp: state.xp + (isNew ? xpReward : 0),
      streakDays: _nextStreak(),
      lastActiveDate: UserProgress.todayKey(),
      masteredTopics: topics,
    );
    await _save();
  }

  Future<void> completeDailyChallenge(int xpReward) async {
    final today = UserProgress.todayKey();
    if (state.lastDailyChallengeDate == today) return;
    state = state.copyWith(
      xp: state.xp + xpReward,
      streakDays: _nextStreak(),
      lastActiveDate: today,
      lastDailyChallengeDate: today,
    );
    await _save();
  }
}
