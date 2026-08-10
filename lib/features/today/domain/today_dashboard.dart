import '../../habits/domain/habit_models.dart';
import '../../gamification/domain/streak_service.dart';

enum TodaySection { morning, afternoon, evening, anytime }

final class TodayHabitItem {
  const TodayHabitItem({
    required this.aggregate,
    this.entry,
    this.streak = const HabitStreak(count: 0, unit: HabitStreakUnit.days),
  });

  final HabitAggregate aggregate;
  final HabitEntry? entry;
  final HabitStreak streak;
}

final class TodayDashboard {
  const TodayDashboard({
    required this.date,
    required this.sections,
    this.perfectDayStreak = 0,
  });

  final LocalDate date;
  final Map<TodaySection, List<TodayHabitItem>> sections;
  final int perfectDayStreak;

  bool get isEmpty => sections.values.every((habits) => habits.isEmpty);

  DailyCompletionSummary get completion {
    var totalScheduled = 0;
    var completedHabits = 0;
    var completedEquivalent = 0.0;
    for (final item in sections.values.expand((items) => items)) {
      final entry = item.entry;
      if (entry?.status == HabitEntryStatus.skipped) continue;
      totalScheduled++;
      if (entry?.status == HabitEntryStatus.completed) {
        completedHabits++;
        completedEquivalent++;
        continue;
      }
      if (entry?.status != HabitEntryStatus.partial) continue;
      final habit = item.aggregate.habit;
      final progress = switch (habit.type) {
        HabitType.numeric => (entry?.numericValue ?? 0) / habit.targetValue!,
        HabitType.timed => (entry?.durationSeconds ?? 0) / habit.targetValue!,
        HabitType.binary || HabitType.avoidance => 0.0,
      };
      completedEquivalent += progress.clamp(0, 1);
    }
    return DailyCompletionSummary(
      totalScheduled: totalScheduled,
      completedHabits: completedHabits,
      completedEquivalent: completedEquivalent,
    );
  }

  Iterable<MapEntry<TodaySection, List<TodayHabitItem>>> get nonEmptySections =>
      sections.entries.where((entry) => entry.value.isNotEmpty);
}

final class DailyCompletionSummary {
  const DailyCompletionSummary({
    required this.totalScheduled,
    required this.completedHabits,
    required this.completedEquivalent,
  });

  final int totalScheduled;
  final int completedHabits;
  final double completedEquivalent;

  double get fraction => totalScheduled == 0
      ? 0
      : (completedEquivalent / totalScheduled).clamp(0, 1);

  int get percentage => (fraction * 100).round();
}
