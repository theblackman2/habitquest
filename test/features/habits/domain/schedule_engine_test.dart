import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';

void main() {
  const engine = DefaultScheduleEngine();

  test('daily schedules are due inside inclusive habit boundaries', () {
    final habit = _habit(
      startDate: LocalDate(2026, 8, 5),
      endDate: LocalDate(2026, 8, 7),
    );
    final schedule = HabitSchedule.daily(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    );

    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 8, 5),
          )
          .isDue,
      isTrue,
    );
    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 8, 7),
          )
          .isDue,
      isTrue,
    );
    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 8, 8),
          )
          .exclusion,
      ScheduleExclusion.afterHabitEnd,
    );
  });

  test('selected-day schedules use ISO weekdays', () {
    final habit = _habit(startDate: LocalDate(2026, 8, 1));
    final schedule = HabitSchedule.selectedDays(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
      weekdays: {DateTime.monday, DateTime.wednesday},
    );

    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 8, 5),
          )
          .isDue,
      isTrue,
    );
    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 8, 6),
          )
          .exclusion,
      ScheduleExclusion.unscheduledWeekday,
    );
  });

  test('pause periods override an otherwise scheduled occurrence', () {
    final habit = _habit(startDate: LocalDate(2026, 8, 1));
    final schedule = HabitSchedule.daily(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    );
    final pause = HabitPausePeriod(
      id: 'pause-1',
      habitId: habit.id,
      startDate: LocalDate(2026, 8, 5),
      endDate: LocalDate(2026, 8, 6),
      createdAt: DateTime.utc(2026, 8, 5),
    );

    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 8, 5),
            pausePeriods: [pause],
          )
          .exclusion,
      ScheduleExclusion.paused,
    );
  });

  test('rejects records belonging to another habit', () {
    final habit = _habit(startDate: LocalDate(2026, 8, 1));
    final schedule = HabitSchedule.daily(
      id: 'schedule-1',
      habitId: 'another-habit',
      timezoneId: 'Africa/Kinshasa',
    );

    expect(
      () => engine.evaluate(
        habit: habit,
        schedule: schedule,
        date: LocalDate(2026, 8, 5),
      ),
      throwsArgumentError,
    );
  });
}

Habit _habit({required LocalDate startDate, LocalDate? endDate}) {
  return Habit(
    id: 'habit-1',
    name: 'Read',
    type: HabitType.binary,
    iconCode: 'book',
    colorValue: 1,
    difficulty: HabitDifficulty.easy,
    startDate: startDate,
    endDate: endDate,
    status: HabitStatus.active,
    createdAt: DateTime.utc(2026, 8, 1),
    updatedAt: DateTime.utc(2026, 8, 1),
  );
}
