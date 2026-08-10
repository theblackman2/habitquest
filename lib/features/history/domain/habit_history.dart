import '../../habits/domain/habit_models.dart';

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
  });

  final HabitAggregate aggregate;
  final int firstWeekday;
  final List<HabitHeatmapDay> days;
  final List<HabitEntry> entries;
}
