import '../../habits/domain/habit_models.dart';
import '../../gamification/domain/streak_service.dart';

enum HabitHeatmapState {
  unscheduled,
  missed,
  partial,
  completed,
  skipped,
  paused,
}

final class HabitHeatmapDay {
  const HabitHeatmapDay({required this.date, required this.state, this.entry});

  final LocalDate date;
  final HabitHeatmapState state;
  final HabitEntry? entry;
}

final class HabitHistory {
  const HabitHistory({
    required this.aggregate,
    required this.firstWeekday,
    required this.days,
    required this.entries,
    required this.statistics,
  });

  final HabitAggregate aggregate;
  final int firstWeekday;
  final List<HabitHeatmapDay> days;
  final List<HabitEntry> entries;
  final HabitStatistics statistics;
}

final class HabitStatistics {
  const HabitStatistics({
    required this.totalCompletions,
    required this.completionPercentage,
    required this.currentStreak,
  });

  final int totalCompletions;
  final int completionPercentage;
  final HabitStreak currentStreak;
}
