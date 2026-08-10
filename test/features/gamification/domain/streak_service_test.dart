import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/gamification/domain/streak_service.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';

void main() {
  final service = StreakService();

  test('habit streak follows selected days and ignores skips and pauses', () {
    final aggregate = _aggregate(
      id: 'habit-1',
      start: LocalDate(2026, 8, 3),
      schedule: (habitId) => HabitSchedule.selectedDays(
        id: 'schedule-1',
        habitId: habitId,
        timezoneId: 'Africa/Kinshasa',
        weekdays: {DateTime.monday, DateTime.wednesday},
      ),
    );
    final instant = DateTime.utc(2026, 8, 19, 9);
    final streak = service.habitStreak(
      aggregate: aggregate,
      today: LocalDate(2026, 8, 20),
      entries: [
        _entry('habit-1', LocalDate(2026, 8, 19), instant),
        _entry('habit-1', LocalDate(2026, 8, 17), instant),
        _entry(
          'habit-1',
          LocalDate(2026, 8, 12),
          instant,
          status: HabitEntryStatus.skipped,
        ),
        _entry('habit-1', LocalDate(2026, 8, 5), instant),
        _entry('habit-1', LocalDate(2026, 8, 3), instant),
      ],
      pausePeriods: [
        HabitPausePeriod(
          id: 'pause-1',
          habitId: 'habit-1',
          startDate: LocalDate(2026, 8, 10),
          endDate: LocalDate(2026, 8, 10),
          createdAt: instant,
        ),
      ],
      weekStart: WeekStart.monday,
    );

    expect(streak.count, 4);
    expect(streak.unit, HabitStreakUnit.days);
  });

  test('period quota streak advances once for each successful week', () {
    final aggregate = _aggregate(
      id: 'quota',
      start: LocalDate(2026, 8, 3),
      schedule: (habitId) => HabitSchedule.periodQuota(
        id: 'schedule-quota',
        habitId: habitId,
        timezoneId: 'Africa/Kinshasa',
        timesPerPeriod: 2,
        period: SchedulePeriod.week,
      ),
    );
    final instant = DateTime.utc(2026, 8, 16, 9);
    final streak = service.habitStreak(
      aggregate: aggregate,
      today: LocalDate(2026, 8, 19),
      entries: [
        _entry('quota', LocalDate(2026, 8, 10), instant),
        _entry('quota', LocalDate(2026, 8, 14), instant),
        _entry('quota', LocalDate(2026, 8, 3), instant),
        _entry('quota', LocalDate(2026, 8, 7), instant),
      ],
      pausePeriods: const [],
      weekStart: WeekStart.monday,
    );

    expect(streak.count, 2);
    expect(streak.unit, HabitStreakUnit.weeks);
  });

  test('perfect-day streak gives today grace and treats skips as neutral', () {
    final first = _aggregate(
      id: 'first',
      start: LocalDate(2026, 8, 10),
      schedule: _daily,
    );
    final second = _aggregate(
      id: 'second',
      start: LocalDate(2026, 8, 10),
      schedule: _daily,
    );
    final instant = DateTime.utc(2026, 8, 12, 9);

    final streak = service.perfectDayStreak(
      habits: [first, second],
      today: LocalDate(2026, 8, 13),
      entries: [
        _entry('first', LocalDate(2026, 8, 12), instant),
        _entry(
          'second',
          LocalDate(2026, 8, 12),
          instant,
          status: HabitEntryStatus.skipped,
        ),
        _entry('first', LocalDate(2026, 8, 11), instant),
        _entry('second', LocalDate(2026, 8, 11), instant),
        _entry('first', LocalDate(2026, 8, 10), instant),
      ],
      pausePeriods: const [],
      weekStart: WeekStart.monday,
    );

    expect(streak, 2);
  });
}

HabitSchedule _daily(String habitId) => HabitSchedule.daily(
  id: 'schedule-$habitId',
  habitId: habitId,
  timezoneId: 'Africa/Kinshasa',
);

HabitAggregate _aggregate({
  required String id,
  required LocalDate start,
  required HabitSchedule Function(String habitId) schedule,
}) {
  final instant = DateTime.utc(2026, 8, 3);
  final habit = Habit(
    id: id,
    name: id,
    type: HabitType.binary,
    iconCode: 'flag',
    colorValue: 0xFF6C5CE7,
    difficulty: HabitDifficulty.easy,
    startDate: start,
    status: HabitStatus.active,
    createdAt: instant,
    updatedAt: instant,
  );
  return HabitAggregate(habit: habit, schedule: schedule(id));
}

HabitEntry _entry(
  String habitId,
  LocalDate date,
  DateTime instant, {
  HabitEntryStatus status = HabitEntryStatus.completed,
}) => HabitEntry(
  id: '$habitId-$date',
  habitId: habitId,
  logicalDate: date,
  status: status,
  completedAt: status == HabitEntryStatus.completed ? instant : null,
  createdAt: instant,
  updatedAt: instant,
);
