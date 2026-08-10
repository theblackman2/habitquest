import '../../gamification/domain/gamification_service.dart';
import '../../gamification/domain/streak_service.dart';
import '../../habits/domain/habit_models.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../domain/achievement.dart';

final class AchievementMetricsCalculator {
  AchievementMetricsCalculator({StreakService? streaks})
    : _streaks = streaks ?? StreakService();

  final StreakService _streaks;

  Future<AchievementMetrics> calculate({
    required HabitRepository habits,
    required GamificationService gamification,
    required String habitId,
    required LocalDate logicalDate,
    required WeekStart weekStart,
  }) async {
    final aggregate = await habits.findById(habitId);
    if (aggregate == null) throw StateError('Habit not found');
    final entries = await habits.watchAllEntries().first;
    final pauses = await habits.watchAllPausePeriods().first;
    final activeHabits = await habits.watchActive().first;
    final totalExperience = await gamification.watchTotalExperience().first;
    final streak = _streaks.habitStreak(
      aggregate: aggregate,
      today: logicalDate,
      entries: entries,
      pausePeriods: pauses,
      weekStart: weekStart,
    );
    return AchievementMetrics(
      completedHabits: entries
          .where((entry) => entry.status == HabitEntryStatus.completed)
          .length,
      habitStreak: streak.count,
      perfectDayStreak: _streaks.perfectDayStreak(
        habits: activeHabits,
        today: logicalDate,
        entries: entries,
        pausePeriods: pauses,
        weekStart: weekStart,
      ),
      level: gamification.calculateLevel(totalExperience).level,
    );
  }
}
