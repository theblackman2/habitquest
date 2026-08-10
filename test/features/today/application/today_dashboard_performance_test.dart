import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';
import 'package:habitquest/features/today/application/today_dashboard_service.dart';
import 'package:habitquest/features/today/domain/today_dashboard.dart';

void main() {
  test(
    'projects 500 habits and 100,000 entries within the dashboard budget',
    () {
      final today = LocalDate(2026, 8, 10);
      final instant = DateTime.utc(2026, 8, 10, 8);
      final habits = List.generate(
        500,
        (index) => _aggregate(index, today.addDays(-199), instant),
        growable: false,
      );
      final history = List.generate(100000, (index) {
        final habitIndex = index ~/ 200;
        final dayOffset = index % 200;
        return HabitEntry(
          id: 'entry-$habitIndex-$dayOffset',
          habitId: 'habit-$habitIndex',
          logicalDate: today.addDays(-dayOffset),
          status: HabitEntryStatus.completed,
          completedAt: instant,
          createdAt: instant,
          updatedAt: instant,
        );
      }, growable: false);
      final recentEntries = history
          .where((entry) => !entry.logicalDate.isBefore(today.addDays(-30)))
          .toList(growable: false);
      final stopwatch = Stopwatch()..start();

      final dashboard = TodayDashboardService().build(
        date: today,
        habits: habits,
        entries: recentEntries,
        pausePeriods: const [],
        streakEntries: history,
        allPausePeriods: const [],
        weekStart: WeekStart.monday,
      );
      stopwatch.stop();

      expect(dashboard.sections[TodaySection.anytime], hasLength(500));
      expect(dashboard.completion.percentage, 100);
      expect(dashboard.perfectDayStreak, 200);
      expect(stopwatch.elapsed, lessThan(const Duration(milliseconds: 500)));
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}

HabitAggregate _aggregate(int index, LocalDate startDate, DateTime instant) {
  final id = 'habit-$index';
  return HabitAggregate(
    habit: Habit(
      id: id,
      name: 'Habit $index',
      type: HabitType.binary,
      iconCode: 'check',
      colorValue: 0xFF6C5CE7,
      difficulty: HabitDifficulty.easy,
      startDate: startDate,
      status: HabitStatus.active,
      createdAt: instant,
      updatedAt: instant,
    ),
    schedule: HabitSchedule.daily(
      id: 'schedule-$index',
      habitId: id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}
