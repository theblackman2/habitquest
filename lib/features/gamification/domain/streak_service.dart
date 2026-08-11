import '../../habits/domain/habit_models.dart';
import '../../settings/application/habit_preferences_controller.dart';

enum HabitStreakUnit { days, weeks, months }

final class HabitStreak {
  const HabitStreak({required this.count, required this.unit});

  final int count;
  final HabitStreakUnit unit;
}

final class StreakService {
  StreakService({ScheduleEngine? scheduleEngine})
    : _scheduleEngine = scheduleEngine ?? const DefaultScheduleEngine();

  final ScheduleEngine _scheduleEngine;

  HabitStreak habitStreak({
    required HabitAggregate aggregate,
    required LocalDate today,
    required Iterable<HabitEntry> entries,
    required Iterable<HabitPausePeriod> pausePeriods,
    required WeekStart weekStart,
  }) {
    if (aggregate.schedule.type == HabitScheduleType.periodQuota) {
      return _periodStreak(
        aggregate: aggregate,
        today: today,
        entries: entries,
        pausePeriods: pausePeriods,
        weekStart: weekStart,
      );
    }
    final entriesByDate = {
      for (final entry in entries.where(
        (entry) => entry.habitId == aggregate.habit.id,
      ))
        entry.logicalDate: entry,
    };
    final habitPauses = pausePeriods
        .where((pause) => pause.habitId == aggregate.habit.id)
        .toList(growable: false);
    var cursor = today;
    var streak = 0;
    while (!cursor.isBefore(aggregate.habit.startDate)) {
      final evaluation = _scheduleEngine.evaluate(
        habit: aggregate.habit,
        schedule: aggregate.schedule,
        date: cursor,
        pausePeriods: habitPauses,
        weekStartWeekday: _weekStart(weekStart),
      );
      if (!evaluation.isDue) {
        cursor = cursor.addDays(-1);
        continue;
      }
      final entry = entriesByDate[cursor];
      if (entry?.status == HabitEntryStatus.completed) {
        streak++;
      } else if (entry?.status == HabitEntryStatus.skipped ||
          (cursor == today && entry?.status != HabitEntryStatus.failed)) {
        // Neutral: skipped occurrences and an unfinished current day do not
        // advance or break a streak.
      } else {
        break;
      }
      cursor = cursor.addDays(-1);
    }
    return HabitStreak(count: streak, unit: HabitStreakUnit.days);
  }

  int perfectDayStreak({
    required Iterable<HabitAggregate> habits,
    required LocalDate today,
    required Iterable<HabitEntry> entries,
    required Iterable<HabitPausePeriod> pausePeriods,
    required WeekStart weekStart,
  }) {
    final aggregates = habits.toList();
    if (aggregates.isEmpty) return 0;
    final earliest = aggregates
        .map((aggregate) => aggregate.habit.startDate)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final entriesByHabitAndDate = <String, Map<LocalDate, HabitEntry>>{};
    for (final entry in entries) {
      (entriesByHabitAndDate[entry.habitId] ??= {})[entry.logicalDate] = entry;
    }
    final pausesByHabit = <String, List<HabitPausePeriod>>{};
    for (final pause in pausePeriods) {
      (pausesByHabit[pause.habitId] ??= []).add(pause);
    }
    var cursor = today;
    var streak = 0;
    while (!cursor.isBefore(earliest)) {
      var scheduled = 0;
      var complete = true;
      for (final aggregate in aggregates) {
        final habitId = aggregate.habit.id;
        final entry = entriesByHabitAndDate[habitId]?[cursor];
        if (entry?.status == HabitEntryStatus.skipped) continue;

        final schedule = aggregate.schedule;
        final isQuota = schedule.type == HabitScheduleType.periodQuota;
        bool due;
        if (isQuota) {
          due = entry?.status == HabitEntryStatus.completed;
        } else {
          // Fast-path checks for common schedule types to avoid creating
          // ScheduleEvaluation objects and repeated engine calls.
          if (cursor.isBefore(aggregate.habit.startDate)) continue;
          final habitStatus = aggregate.habit.status;
          if (habitStatus != HabitStatus.active) {
            if (habitStatus == HabitStatus.paused) continue;
            continue;
          }
          final pauses = pausesByHabit[habitId] ?? const <HabitPausePeriod>[];
          if (pauses.any((p) => p.contains(cursor))) continue;

          switch (schedule.type) {
            case HabitScheduleType.daily:
              due = true;
              break;
            case HabitScheduleType.selectedDays:
            case HabitScheduleType.weekdays:
            case HabitScheduleType.weekends:
              due = schedule.weekdays.contains(cursor.weekday);
              break;
            case HabitScheduleType.interval:
              final days = cursor.daysSince(schedule.anchorDate!);
              due = days >= 0 && days % schedule.intervalDays! == 0;
              break;
            case HabitScheduleType.specificDates:
              due = schedule.dates.contains(cursor);
              break;
            case HabitScheduleType.periodQuota:
              due = false; // handled earlier
              break;
          }
        }

        if (!due) continue;
        scheduled++;
        if (entry?.status != HabitEntryStatus.completed) complete = false;
      }
      if (scheduled == 0) {
        cursor = cursor.addDays(-1);
        continue;
      }
      if (complete) {
        streak++;
      } else if (cursor != today) {
        break;
      }
      cursor = cursor.addDays(-1);
    }
    return streak;
  }

  HabitStreak _periodStreak({
    required HabitAggregate aggregate,
    required LocalDate today,
    required Iterable<HabitEntry> entries,
    required Iterable<HabitPausePeriod> pausePeriods,
    required WeekStart weekStart,
  }) {
    final schedule = aggregate.schedule;
    final habitEntries = entries
        .where((entry) => entry.habitId == aggregate.habit.id)
        .toList(growable: false);
    final habitPauses = pausePeriods
        .where((pause) => pause.habitId == aggregate.habit.id)
        .toList(growable: false);
    var period = _periodContaining(today, schedule.period!, weekStart);
    var streak = 0;
    var isCurrent = true;
    while (!period.$2.isBefore(aggregate.habit.startDate)) {
      final entirelyPaused = _everyDate(
        period.$1,
        period.$2,
      ).every((date) => habitPauses.any((pause) => pause.contains(date)));
      if (entirelyPaused) {
        period = _previousPeriod(period.$1, schedule.period!, weekStart);
        isCurrent = false;
        continue;
      }
      final completed = habitEntries
          .where(
            (entry) =>
                entry.status == HabitEntryStatus.completed &&
                !entry.logicalDate.isBefore(period.$1) &&
                !entry.logicalDate.isAfter(period.$2),
          )
          .length;
      if (completed >= schedule.timesPerPeriod!) {
        streak++;
      } else if (!isCurrent) {
        break;
      }
      period = _previousPeriod(period.$1, schedule.period!, weekStart);
      isCurrent = false;
    }
    return HabitStreak(
      count: streak,
      unit: schedule.period == SchedulePeriod.week
          ? HabitStreakUnit.weeks
          : HabitStreakUnit.months,
    );
  }

  (LocalDate, LocalDate) _periodContaining(
    LocalDate date,
    SchedulePeriod period,
    WeekStart weekStart,
  ) {
    if (period == SchedulePeriod.month) {
      final start = LocalDate(date.year, date.month, 1);
      final next = date.month == 12
          ? LocalDate(date.year + 1, 1, 1)
          : LocalDate(date.year, date.month + 1, 1);
      return (start, next.addDays(-1));
    }
    final offset = (date.weekday - _weekStart(weekStart) + 7) % 7;
    final start = date.addDays(-offset);
    return (start, start.addDays(6));
  }

  (LocalDate, LocalDate) _previousPeriod(
    LocalDate start,
    SchedulePeriod period,
    WeekStart weekStart,
  ) => _periodContaining(start.addDays(-1), period, weekStart);

  Iterable<LocalDate> _everyDate(LocalDate start, LocalDate end) sync* {
    var date = start;
    while (!date.isAfter(end)) {
      yield date;
      date = date.addDays(1);
    }
  }

  int _weekStart(WeekStart value) =>
      value == WeekStart.monday ? DateTime.monday : DateTime.sunday;
}
