import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/history/application/month_calendar_service.dart';
import 'package:habitquest/features/history/domain/month_calendar.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';

void main() {
  final now = DateTime.utc(2026, 8, 1, 8);

  test('summarizes completed, partial, missed, skipped, and future days', () {
    final binary = _aggregate(id: 'binary');
    final numeric = _aggregate(
      id: 'numeric',
      type: HabitType.numeric,
      targetValue: 8,
      unit: 'glasses',
    );
    final calendar = MonthCalendarService().build(
      year: 2026,
      month: 8,
      today: LocalDate(2026, 8, 5),
      habits: [binary, numeric],
      entries: [
        _entry('binary', 1, HabitEntryStatus.completed),
        _entry('numeric', 1, HabitEntryStatus.partial, numericValue: 4),
        _entry('binary', 2, HabitEntryStatus.completed),
        _entry('numeric', 2, HabitEntryStatus.completed, numericValue: 8),
        _entry('binary', 3, HabitEntryStatus.skipped),
        _entry('numeric', 3, HabitEntryStatus.skipped),
      ],
      pausePeriods: const [],
      weekStart: WeekStart.monday,
    );

    expect(calendar.firstWeekday, DateTime.monday);
    expect(calendar.day(1).state, CalendarDayState.partial);
    expect(calendar.day(1).percentage, 75);
    expect(calendar.day(2).state, CalendarDayState.complete);
    expect(calendar.day(3).state, CalendarDayState.none);
    expect(calendar.day(4).state, CalendarDayState.missed);
    expect(calendar.day(6).state, CalendarDayState.none);
  });

  test('replays quota state without using entries from later days', () {
    final habit = _aggregate(
      id: 'weekly',
      schedule: HabitSchedule.periodQuota(
        id: 'schedule-weekly',
        habitId: 'weekly',
        timezoneId: 'Africa/Kinshasa',
        timesPerPeriod: 1,
        period: SchedulePeriod.week,
      ),
    );
    final calendar = MonthCalendarService().build(
      year: 2026,
      month: 8,
      today: LocalDate(2026, 8, 10),
      habits: [habit],
      entries: [_entry('weekly', 3, HabitEntryStatus.completed)],
      pausePeriods: const [],
      weekStart: WeekStart.monday,
    );

    expect(calendar.day(3).state, CalendarDayState.complete);
    expect(calendar.day(4).state, CalendarDayState.none);
    expect(calendar.day(10).state, CalendarDayState.missed);
  });

  test('excludes paused dates and preserves earlier archived history', () {
    final archived = _aggregate(
      id: 'archived',
      status: HabitStatus.archived,
      archivedAt: DateTime.utc(2026, 8, 4),
    );
    final calendar = MonthCalendarService().build(
      year: 2026,
      month: 8,
      today: LocalDate(2026, 8, 6),
      habits: [archived],
      entries: const [],
      pausePeriods: [
        HabitPausePeriod(
          id: 'pause-1',
          habitId: 'archived',
          startDate: LocalDate(2026, 8, 2),
          endDate: LocalDate(2026, 8, 3),
          createdAt: now,
        ),
      ],
      weekStart: WeekStart.sunday,
    );

    expect(calendar.firstWeekday, DateTime.sunday);
    expect(calendar.day(1).state, CalendarDayState.missed);
    expect(calendar.day(2).state, CalendarDayState.none);
    expect(calendar.day(3).state, CalendarDayState.none);
    expect(calendar.day(4).state, CalendarDayState.missed);
    expect(calendar.day(5).state, CalendarDayState.none);
  });

  test('builds a seven-day projection across a month boundary', () {
    final calendar = MonthCalendarService().buildWeek(
      startDate: LocalDate(2026, 7, 27),
      today: LocalDate(2026, 8, 2),
      habits: [_aggregate(id: 'binary')],
      entries: [_entry('binary', 1, HabitEntryStatus.completed)],
      pausePeriods: const [],
      weekStart: WeekStart.monday,
    );

    expect(calendar.days, hasLength(7));
    expect(calendar.startDate, LocalDate(2026, 7, 27));
    expect(calendar.endDate, LocalDate(2026, 8, 2));
    expect(calendar.days[5].date, LocalDate(2026, 8, 1));
    expect(calendar.days[5].state, CalendarDayState.complete);
  });

  test('selected day retains skipped entries for correction', () {
    final day = MonthCalendarService().buildDay(
      date: LocalDate(2026, 8, 3),
      today: LocalDate(2026, 8, 10),
      habits: [_aggregate(id: 'binary')],
      entries: [_entry('binary', 3, HabitEntryStatus.skipped)],
      pausePeriods: const [],
      weekStart: WeekStart.monday,
    );

    expect(day.items, hasLength(1));
    expect(day.items.single.entry?.status, HabitEntryStatus.skipped);
  });
}

HabitAggregate _aggregate({
  required String id,
  HabitType type = HabitType.binary,
  double? targetValue,
  String? unit,
  HabitStatus status = HabitStatus.active,
  DateTime? archivedAt,
  HabitSchedule? schedule,
}) {
  final instant = DateTime.utc(2026, 7, 1);
  return HabitAggregate(
    habit: Habit(
      id: id,
      name: id,
      type: type,
      iconCode: 'check',
      colorValue: 0xFF6C5CE7,
      difficulty: HabitDifficulty.easy,
      targetValue: targetValue,
      unit: unit,
      startDate: LocalDate(2026, 8, 1),
      status: status,
      createdAt: instant,
      updatedAt: instant,
      archivedAt: archivedAt,
    ),
    schedule:
        schedule ??
        HabitSchedule.daily(
          id: 'schedule-$id',
          habitId: id,
          timezoneId: 'Africa/Kinshasa',
        ),
  );
}

HabitEntry _entry(
  String habitId,
  int day,
  HabitEntryStatus status, {
  double? numericValue,
}) {
  final instant = DateTime.utc(2026, 8, day, 8);
  return HabitEntry(
    id: 'entry-$habitId-$day',
    habitId: habitId,
    logicalDate: LocalDate(2026, 8, day),
    status: status,
    numericValue: numericValue,
    completedAt: status == HabitEntryStatus.completed ? instant : null,
    createdAt: instant,
    updatedAt: instant,
  );
}
