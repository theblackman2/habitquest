import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';
import 'package:habitquest/features/today/application/today_dashboard_service.dart';
import 'package:habitquest/features/today/domain/today_dashboard.dart';

void main() {
  test('groups due habits and excludes pauses and satisfied quotas', () {
    final date = LocalDate(2026, 8, 12);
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
    final instant = DateTime.utc(2026, 8, 11, 8);

    final dashboard = TodayDashboardService().build(
      date: date,
      habits: [morning, paused, quota],
      entries: [
        HabitEntry(
          id: 'quota-entry',
          habitId: 'quota',
          logicalDate: date.addDays(-1),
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

  test('retains a period quota completed today for daily progress', () {
    final date = LocalDate(2026, 8, 10);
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
    final instant = DateTime.utc(2026, 8, 10, 9);
    final dashboard = TodayDashboardService().build(
      date: date,
      habits: [quota],
      entries: [
        HabitEntry(
          id: 'entry-1',
          habitId: 'quota',
          logicalDate: date,
          status: HabitEntryStatus.completed,
          completedAt: instant,
          createdAt: instant,
          updatedAt: instant,
        ),
      ],
      pausePeriods: const [],
      weekStart: WeekStart.monday,
    );

    expect(dashboard.completion.completedHabits, 1);
    expect(dashboard.completion.percentage, 100);
  });

  test('counts partial progress proportionally and excludes skips', () {
    final instant = DateTime.utc(2026, 8, 10, 9);
    final date = LocalDate(2026, 8, 10);
    final completed = _aggregate(
      id: 'completed',
      schedule: _dailySchedule('completed'),
    );
    final numeric = _aggregate(
      id: 'numeric',
      type: HabitType.numeric,
      targetValue: 8,
      unit: 'glasses',
      schedule: _dailySchedule('numeric'),
    );
    final skipped = _aggregate(
      id: 'skipped',
      schedule: _dailySchedule('skipped'),
    );
    final pending = _aggregate(
      id: 'pending',
      schedule: _dailySchedule('pending'),
    );
    final dashboard = TodayDashboardService().build(
      date: date,
      habits: [completed, numeric, skipped, pending],
      entries: [
        _entry('completed', date, HabitEntryStatus.completed, instant),
        _entry(
          'numeric',
          date,
          HabitEntryStatus.partial,
          instant,
          numericValue: 4,
        ),
        _entry('skipped', date, HabitEntryStatus.skipped, instant),
      ],
      pausePeriods: const [],
      weekStart: WeekStart.monday,
    );

    expect(dashboard.completion.totalScheduled, 3);
    expect(dashboard.completion.completedHabits, 1);
    expect(dashboard.completion.completedEquivalent, 1.5);
    expect(dashboard.completion.percentage, 50);
  });
}

HabitSchedule Function(String) _dailySchedule(String id) =>
    (habitId) => HabitSchedule.daily(
      id: 'schedule-$id',
      habitId: habitId,
      timezoneId: 'Africa/Kinshasa',
    );

HabitEntry _entry(
  String habitId,
  LocalDate date,
  HabitEntryStatus status,
  DateTime instant, {
  double? numericValue,
}) => HabitEntry(
  id: 'entry-$habitId',
  habitId: habitId,
  logicalDate: date,
  status: status,
  numericValue: numericValue,
  completedAt: status == HabitEntryStatus.completed ? instant : null,
  createdAt: instant,
  updatedAt: instant,
);

HabitAggregate _aggregate({
  required String id,
  required HabitSchedule Function(String habitId) schedule,
  HabitType type = HabitType.binary,
  double? targetValue,
  String? unit,
}) {
  final instant = DateTime.utc(2026, 8, 1);
  final habit = Habit(
    id: id,
    name: id,
    type: type,
    iconCode: 'flag',
    colorValue: 0xFF6C5CE7,
    difficulty: HabitDifficulty.easy,
    targetValue: targetValue,
    unit: unit,
    startDate: LocalDate(2026, 8, 1),
    status: HabitStatus.active,
    createdAt: instant,
    updatedAt: instant,
  );
  return HabitAggregate(habit: habit, schedule: schedule(id));
}
