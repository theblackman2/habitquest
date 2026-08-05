import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';

void main() {
  final now = DateTime.utc(2026, 8, 5, 12);

  test('logical dates round-trip without acquiring a timezone', () {
    final date = LocalDate.parse('2026-08-05');

    expect(date.toIso8601String(), '2026-08-05');
    expect(date.weekday, DateTime.wednesday);
    expect(date.addDays(1), LocalDate(2026, 8, 6));
    expect(() => LocalDate.parse('2026-02-30'), throwsArgumentError);
  });

  test('habit targets match the selected tracking type', () {
    expect(
      () => Habit(
        id: 'habit-1',
        name: 'Read',
        type: HabitType.numeric,
        iconCode: 'book',
        colorValue: 1,
        difficulty: HabitDifficulty.easy,
        startDate: LocalDate(2026, 8, 5),
        status: HabitStatus.active,
        createdAt: now,
        updatedAt: now,
      ),
      throwsArgumentError,
    );

    final habit = Habit(
      id: 'habit-1',
      name: 'Read',
      type: HabitType.numeric,
      iconCode: 'book',
      colorValue: 1,
      difficulty: HabitDifficulty.easy,
      targetValue: 10,
      unit: 'pages',
      startDate: LocalDate(2026, 8, 5),
      status: HabitStatus.active,
      createdAt: now,
      updatedAt: now,
    );
    expect(habit.targetValue, 10);
  });

  test('schedule variants enforce complete and immutable configuration', () {
    final schedule = HabitSchedule.selectedDays(
      id: 'schedule-1',
      habitId: 'habit-1',
      timezoneId: 'Africa/Kinshasa',
      weekdays: {DateTime.monday, DateTime.wednesday},
    );

    expect(schedule.type, HabitScheduleType.selectedDays);
    expect(
      () => schedule.weekdays.add(DateTime.friday),
      throwsUnsupportedError,
    );
    expect(
      () => HabitSchedule.interval(
        id: 'schedule-1',
        habitId: 'habit-1',
        timezoneId: 'Africa/Kinshasa',
        intervalDays: 0,
        anchorDate: LocalDate(2026, 8, 5),
      ),
      throwsArgumentError,
    );
  });

  test('pause periods include both logical date boundaries', () {
    final pause = HabitPausePeriod(
      id: 'pause-1',
      habitId: 'habit-1',
      startDate: LocalDate(2026, 8, 5),
      endDate: LocalDate(2026, 8, 7),
      createdAt: now,
    );

    expect(pause.contains(LocalDate(2026, 8, 5)), isTrue);
    expect(pause.contains(LocalDate(2026, 8, 7)), isTrue);
    expect(pause.contains(LocalDate(2026, 8, 8)), isFalse);
  });

  test('event timestamps must be UTC', () {
    expect(
      () => HabitEntry(
        id: 'entry-1',
        habitId: 'habit-1',
        logicalDate: LocalDate(2026, 8, 5),
        status: HabitEntryStatus.completed,
        completedAt: DateTime(2026, 8, 5),
        createdAt: now,
        updatedAt: now,
      ),
      throwsArgumentError,
    );
  });

  test('paused timer sessions require a UTC pause timestamp', () {
    expect(
      () => HabitTimerSession(
        id: 'timer-1',
        habitId: 'habit-1',
        startedAt: now,
        accumulatedSeconds: 30,
        status: TimerSessionStatus.paused,
      ),
      throwsArgumentError,
    );
  });
}
