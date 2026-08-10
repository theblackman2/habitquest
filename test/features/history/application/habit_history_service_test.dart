import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/history/application/habit_history_service.dart';
import 'package:habitquest/features/history/domain/habit_history.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';

void main() {
  test('builds a week-aligned heatmap with distinct history states', () {
    final history = HabitHistoryService().build(
      aggregate: _aggregate(),
      today: LocalDate(2026, 8, 10),
      entries: [
        _entry(4, HabitEntryStatus.completed),
        _entry(5, HabitEntryStatus.partial, numericValue: 4),
        _entry(6, HabitEntryStatus.skipped),
      ],
      pausePeriods: [
        HabitPausePeriod(
          id: 'pause-1',
          habitId: 'water',
          startDate: LocalDate(2026, 8, 7),
          endDate: LocalDate(2026, 8, 7),
          createdAt: DateTime.utc(2026, 8, 7),
        ),
      ],
      weekStart: WeekStart.monday,
    );

    expect(history.days, hasLength(84));
    expect(history.days.first.date.weekday, DateTime.monday);
    expect(history.days.last.date.weekday, DateTime.sunday);
    expect(_day(history, 4).state, HabitHeatmapState.completed);
    expect(_day(history, 5).state, HabitHeatmapState.partial);
    expect(_day(history, 6).state, HabitHeatmapState.skipped);
    expect(_day(history, 7).state, HabitHeatmapState.paused);
    expect(_day(history, 8).state, HabitHeatmapState.missed);
    expect(_day(history, 11).state, HabitHeatmapState.unscheduled);
    expect(history.entries.first.logicalDate, LocalDate(2026, 8, 6));
    expect(history.statistics.totalCompletions, 1);
    expect(history.statistics.completionPercentage, 30);
    expect(history.statistics.currentStreak.count, 0);
  });
}

HabitHeatmapDay _day(HabitHistory history, int day) =>
    history.days.firstWhere((value) => value.date == LocalDate(2026, 8, day));

HabitAggregate _aggregate() {
  final instant = DateTime.utc(2026, 5, 1);
  return HabitAggregate(
    habit: Habit(
      id: 'water',
      name: 'Water',
      type: HabitType.numeric,
      iconCode: 'water',
      colorValue: 0xFF00B894,
      difficulty: HabitDifficulty.easy,
      targetValue: 8,
      unit: 'glasses',
      startDate: LocalDate(2026, 8, 4),
      status: HabitStatus.active,
      createdAt: instant,
      updatedAt: instant,
    ),
    schedule: HabitSchedule.daily(
      id: 'schedule-water',
      habitId: 'water',
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}

HabitEntry _entry(int day, HabitEntryStatus status, {double? numericValue}) {
  final instant = DateTime.utc(2026, 8, day, 8);
  return HabitEntry(
    id: 'entry-$day',
    habitId: 'water',
    logicalDate: LocalDate(2026, 8, day),
    status: status,
    numericValue: numericValue,
    createdAt: instant,
    updatedAt: instant,
    completedAt: status == HabitEntryStatus.completed ? instant : null,
  );
}
