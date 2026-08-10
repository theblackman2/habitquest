import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';
import 'package:habitquest/features/today/application/today_dashboard_service.dart';
import 'package:habitquest/features/today/domain/today_dashboard.dart';

void main() {
  test('groups due habits and excludes pauses and satisfied quotas', () {
    final date = LocalDate(2026, 8, 10);
    final morning = _aggregate(
      id: 'morning',
      schedule: (habitId) => HabitSchedule.daily(
        id: 'schedule-morning',
        habitId: habitId,
        timezoneId: 'Africa/Kinshasa',
        preferredMinuteOfDay: 8 * 60,
      ),
    );
    final paused = _aggregate(
      id: 'paused',
      schedule: (habitId) => HabitSchedule.daily(
        id: 'schedule-paused',
        habitId: habitId,
        timezoneId: 'Africa/Kinshasa',
      ),
    );
    final quota = _aggregate(
      id: 'quota',
      schedule: (habitId) => HabitSchedule.periodQuota(
        id: 'schedule-quota',
        habitId: habitId,
        timezoneId: 'Africa/Kinshasa',
        timesPerPeriod: 1,
        period: SchedulePeriod.week,
      ),
    );
    final instant = DateTime.utc(2026, 8, 10, 8);

    final dashboard = TodayDashboardService().build(
      date: date,
      habits: [morning, paused, quota],
      entries: [
        HabitEntry(
          id: 'quota-entry',
          habitId: 'quota',
          logicalDate: date,
          status: HabitEntryStatus.completed,
          completedAt: instant,
          createdAt: instant,
          updatedAt: instant,
        ),
      ],
      pausePeriods: [
        HabitPausePeriod(
          id: 'pause-1',
          habitId: 'paused',
          startDate: date,
          createdAt: instant,
        ),
      ],
      weekStart: WeekStart.monday,
    );

    expect(
      dashboard.sections[TodaySection.morning]!.single.aggregate.habit.id,
      'morning',
    );
    expect(dashboard.sections[TodaySection.anytime], isEmpty);
  });

  test('keeps an unmet period quota visible in the anytime section', () {
    final quota = _aggregate(
      id: 'quota',
      schedule: (habitId) => HabitSchedule.periodQuota(
        id: 'schedule-quota',
        habitId: habitId,
        timezoneId: 'Africa/Kinshasa',
        timesPerPeriod: 2,
        period: SchedulePeriod.month,
      ),
    );

    final dashboard = TodayDashboardService().build(
      date: LocalDate(2026, 8, 10),
      habits: [quota],
      entries: const [],
      pausePeriods: const [],
      weekStart: WeekStart.sunday,
    );

    expect(
      dashboard.sections[TodaySection.anytime]!.single.aggregate.habit.id,
      'quota',
    );
  });
}

HabitAggregate _aggregate({
  required String id,
  required HabitSchedule Function(String habitId) schedule,
}) {
  final instant = DateTime.utc(2026, 8, 1);
  final habit = Habit(
    id: id,
    name: id,
    type: HabitType.binary,
    iconCode: 'flag',
    colorValue: 0xFF6C5CE7,
    difficulty: HabitDifficulty.easy,
    startDate: LocalDate(2026, 8, 1),
    status: HabitStatus.active,
    createdAt: instant,
    updatedAt: instant,
  );
  return HabitAggregate(habit: habit, schedule: schedule(id));
}
