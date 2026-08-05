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

  test('weekday and weekend presets split the ISO week', () {
    final habit = _habit(startDate: LocalDate(2026, 8, 1));
    final weekdaySchedule = HabitSchedule.weekdays(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    );
    final weekendSchedule = HabitSchedule.weekends(
      id: 'schedule-2',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    );

    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: weekdaySchedule,
            date: LocalDate(2026, 8, 7),
          )
          .isDue,
      isTrue,
    );
    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: weekendSchedule,
            date: LocalDate(2026, 8, 8),
          )
          .isDue,
      isTrue,
    );
    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: weekdaySchedule,
            date: LocalDate(2026, 8, 8),
          )
          .exclusion,
      ScheduleExclusion.unscheduledWeekday,
    );
  });

  test('interval schedules remain anchored across month boundaries', () {
    final habit = _habit(startDate: LocalDate(2026, 7, 1));
    final schedule = HabitSchedule.interval(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
      intervalDays: 3,
      anchorDate: LocalDate(2026, 7, 30),
    );

    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 8, 2),
          )
          .isDue,
      isTrue,
    );
    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 8, 3),
          )
          .exclusion,
      ScheduleExclusion.outsideInterval,
    );
    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 7, 27),
          )
          .isDue,
      isFalse,
    );
  });

  test('specific-date schedules match logical dates exactly', () {
    final habit = _habit(startDate: LocalDate(2026, 8, 1));
    final schedule = HabitSchedule.specificDates(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
      dates: {LocalDate(2026, 8, 5), LocalDate(2026, 8, 12)},
    );

    expect(
      engine
          .evaluate(
            habit: habit,
            schedule: schedule,
            date: LocalDate(2026, 8, 12),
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
      ScheduleExclusion.notSpecificDate,
    );
  });

  test('timezone identifiers do not relocate logical-date recurrence', () {
    final habit = _habit(startDate: LocalDate(2026, 8, 1));
    final kinshasa = HabitSchedule.interval(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
      intervalDays: 2,
      anchorDate: LocalDate(2026, 8, 1),
    );
    final newYork = HabitSchedule.interval(
      id: 'schedule-2',
      habitId: habit.id,
      timezoneId: 'America/New_York',
      intervalDays: 2,
      anchorDate: LocalDate(2026, 8, 1),
    );
    final date = LocalDate(2026, 8, 5);

    expect(
      engine.evaluate(habit: habit, schedule: kinshasa, date: date).isDue,
      engine.evaluate(habit: habit, schedule: newYork, date: date).isDue,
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
