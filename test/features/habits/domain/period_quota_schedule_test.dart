import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';

void main() {
  const engine = DefaultScheduleEngine();
  final habit = _habit();

  test('weekly habit remains due until its quota is met', () {
    final schedule = HabitSchedule.periodQuota(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
      timesPerPeriod: 3,
      period: SchedulePeriod.week,
    );
    final entries = [
      _entry('one', LocalDate(2026, 8, 3)),
      _entry('two', LocalDate(2026, 8, 5)),
    ];

    final due = engine.evaluate(
      habit: habit,
      schedule: schedule,
      date: LocalDate(2026, 8, 6),
      entries: entries,
    );
    expect(due.isDue, isTrue);
    expect(due.periodProgress?.completed, 2);
    expect(due.periodProgress?.target, 3);

    final met = engine.evaluate(
      habit: habit,
      schedule: schedule,
      date: LocalDate(2026, 8, 6),
      entries: [...entries, _entry('three', LocalDate(2026, 8, 6))],
    );
    expect(met.exclusion, ScheduleExclusion.quotaMet);
    expect(met.periodProgress?.isMet, isTrue);
  });

  test('weekly boundaries honor the configured week start', () {
    final schedule = HabitSchedule.periodQuota(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
      timesPerPeriod: 1,
      period: SchedulePeriod.week,
    );
    final sundayEntry = _entry('sunday', LocalDate(2026, 8, 2));

    final mondayWeek = engine.evaluate(
      habit: habit,
      schedule: schedule,
      date: LocalDate(2026, 8, 3),
      entries: [sundayEntry],
    );
    expect(mondayWeek.isDue, isTrue);
    expect(mondayWeek.periodProgress?.startDate, LocalDate(2026, 8, 3));

    final sundayWeek = engine.evaluate(
      habit: habit,
      schedule: schedule,
      date: LocalDate(2026, 8, 3),
      entries: [sundayEntry],
      weekStartWeekday: DateTime.sunday,
    );
    expect(sundayWeek.exclusion, ScheduleExclusion.quotaMet);
    expect(sundayWeek.periodProgress?.startDate, LocalDate(2026, 8, 2));
  });

  test('monthly boundaries include leap day and exclude adjacent months', () {
    final schedule = HabitSchedule.periodQuota(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
      timesPerPeriod: 2,
      period: SchedulePeriod.month,
    );
    final evaluation = engine.evaluate(
      habit: habit,
      schedule: schedule,
      date: LocalDate(2028, 2, 29),
      entries: [
        _entry('january', LocalDate(2028, 1, 31)),
        _entry('february', LocalDate(2028, 2, 1)),
        _entry('leap-day', LocalDate(2028, 2, 29)),
        _entry('march', LocalDate(2028, 3, 1)),
      ],
    );

    expect(evaluation.exclusion, ScheduleExclusion.quotaMet);
    expect(evaluation.periodProgress?.startDate, LocalDate(2028, 2, 1));
    expect(evaluation.periodProgress?.endDate, LocalDate(2028, 2, 29));
    expect(evaluation.periodProgress?.completed, 2);
  });

  test('partial, skipped, and other-habit entries do not satisfy quota', () {
    final schedule = HabitSchedule.periodQuota(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
      timesPerPeriod: 1,
      period: SchedulePeriod.month,
    );
    final evaluation = engine.evaluate(
      habit: habit,
      schedule: schedule,
      date: LocalDate(2026, 8, 5),
      entries: [
        _entry('partial', LocalDate(2026, 8, 2), HabitEntryStatus.partial),
        _entry('skipped', LocalDate(2026, 8, 3), HabitEntryStatus.skipped),
        _entry(
          'other',
          LocalDate(2026, 8, 4),
          HabitEntryStatus.completed,
          'habit-2',
        ),
      ],
    );

    expect(evaluation.isDue, isTrue);
    expect(evaluation.periodProgress?.completed, 0);
  });
}

Habit _habit() {
  return Habit(
    id: 'habit-1',
    name: 'Exercise',
    type: HabitType.binary,
    iconCode: 'exercise',
    colorValue: 1,
    difficulty: HabitDifficulty.medium,
    startDate: LocalDate(2026, 1, 1),
    status: HabitStatus.active,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

HabitEntry _entry(
  String id,
  LocalDate date, [
  HabitEntryStatus status = HabitEntryStatus.completed,
  String habitId = 'habit-1',
]) {
  final timestamp = DateTime.utc(date.year, date.month, date.day, 12);
  return HabitEntry(
    id: id,
    habitId: habitId,
    logicalDate: date,
    status: status,
    completedAt: status == HabitEntryStatus.completed ? timestamp : null,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
}
