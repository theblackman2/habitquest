import 'package:flutter/foundation.dart';

import 'habit.dart';
import 'habit_schedule.dart';
import 'habit_support_models.dart';
import 'local_date.dart';

enum ScheduleExclusion {
  none,
  beforeHabitStart,
  afterHabitEnd,
  inactiveHabit,
  paused,
  unscheduledWeekday,
  outsideInterval,
  notSpecificDate,
  quotaMet,
}

@immutable
final class ScheduleEvaluation {
  const ScheduleEvaluation({
    required this.date,
    required this.exclusion,
    this.periodProgress,
  });

  final LocalDate date;
  final ScheduleExclusion exclusion;
  final PeriodQuotaProgress? periodProgress;

  bool get isDue => exclusion == ScheduleExclusion.none;
}

@immutable
final class PeriodQuotaProgress {
  const PeriodQuotaProgress({
    required this.startDate,
    required this.endDate,
    required this.completed,
    required this.target,
  });

  final LocalDate startDate;
  final LocalDate endDate;
  final int completed;
  final int target;

  bool get isMet => completed >= target;
}

abstract interface class ScheduleEngine {
  ScheduleEvaluation evaluate({
    required Habit habit,
    required HabitSchedule schedule,
    required LocalDate date,
    Iterable<HabitPausePeriod> pausePeriods = const [],
    Iterable<HabitEntry> entries = const [],
    int weekStartWeekday = DateTime.monday,
  });
}

final class DefaultScheduleEngine implements ScheduleEngine {
  const DefaultScheduleEngine();

  @override
  ScheduleEvaluation evaluate({
    required Habit habit,
    required HabitSchedule schedule,
    required LocalDate date,
    Iterable<HabitPausePeriod> pausePeriods = const [],
    Iterable<HabitEntry> entries = const [],
    int weekStartWeekday = DateTime.monday,
  }) {
    if (habit.id != schedule.habitId) {
      throw ArgumentError.value(
        schedule.habitId,
        'schedule',
        'Schedule belongs to a different habit',
      );
    }

    final boundaryExclusion = _habitBoundaryExclusion(habit, date);
    if (boundaryExclusion != ScheduleExclusion.none) {
      return ScheduleEvaluation(date: date, exclusion: boundaryExclusion);
    }

    if (pausePeriods.any((pause) {
      if (pause.habitId != habit.id) {
        throw ArgumentError.value(
          pause.habitId,
          'pausePeriods',
          'Pause period belongs to a different habit',
        );
      }
      return pause.contains(date);
    })) {
      return ScheduleEvaluation(
        date: date,
        exclusion: ScheduleExclusion.paused,
      );
    }

    return switch (schedule.type) {
      HabitScheduleType.daily => ScheduleEvaluation(
        date: date,
        exclusion: ScheduleExclusion.none,
      ),
      HabitScheduleType.selectedDays => ScheduleEvaluation(
        date: date,
        exclusion: schedule.weekdays.contains(date.weekday)
            ? ScheduleExclusion.none
            : ScheduleExclusion.unscheduledWeekday,
      ),
      HabitScheduleType.weekdays ||
      HabitScheduleType.weekends => ScheduleEvaluation(
        date: date,
        exclusion: schedule.weekdays.contains(date.weekday)
            ? ScheduleExclusion.none
            : ScheduleExclusion.unscheduledWeekday,
      ),
      HabitScheduleType.interval => ScheduleEvaluation(
        date: date,
        exclusion: _isIntervalDate(schedule, date)
            ? ScheduleExclusion.none
            : ScheduleExclusion.outsideInterval,
      ),
      HabitScheduleType.specificDates => ScheduleEvaluation(
        date: date,
        exclusion: schedule.dates.contains(date)
            ? ScheduleExclusion.none
            : ScheduleExclusion.notSpecificDate,
      ),
      HabitScheduleType.periodQuota => _evaluatePeriodQuota(
        habit: habit,
        schedule: schedule,
        date: date,
        entries: entries,
        weekStartWeekday: weekStartWeekday,
      ),
    };
  }

  ScheduleEvaluation _evaluatePeriodQuota({
    required Habit habit,
    required HabitSchedule schedule,
    required LocalDate date,
    required Iterable<HabitEntry> entries,
    required int weekStartWeekday,
  }) {
    if (weekStartWeekday != DateTime.monday &&
        weekStartWeekday != DateTime.sunday) {
      throw ArgumentError.value(
        weekStartWeekday,
        'weekStartWeekday',
        'Only Monday or Sunday is supported',
      );
    }
    final (startDate, endDate) = switch (schedule.period!) {
      SchedulePeriod.week => _weekWindow(date, weekStartWeekday),
      SchedulePeriod.month => _monthWindow(date),
    };
    var completed = 0;
    for (final entry in entries) {
      if (entry.habitId != habit.id ||
          entry.status != HabitEntryStatus.completed) {
        continue;
      }
      if (!entry.logicalDate.isBefore(startDate) &&
          !entry.logicalDate.isAfter(endDate)) {
        completed++;
      }
    }
    final progress = PeriodQuotaProgress(
      startDate: startDate,
      endDate: endDate,
      completed: completed,
      target: schedule.timesPerPeriod!,
    );
    return ScheduleEvaluation(
      date: date,
      exclusion: progress.isMet
          ? ScheduleExclusion.quotaMet
          : ScheduleExclusion.none,
      periodProgress: progress,
    );
  }

  (LocalDate, LocalDate) _weekWindow(LocalDate date, int weekStartWeekday) {
    final offset = (date.weekday - weekStartWeekday + 7) % 7;
    final start = date.addDays(-offset);
    return (start, start.addDays(6));
  }

  (LocalDate, LocalDate) _monthWindow(LocalDate date) {
    final start = LocalDate(date.year, date.month, 1);
    final nextMonth = date.month == 12
        ? LocalDate(date.year + 1, 1, 1)
        : LocalDate(date.year, date.month + 1, 1);
    return (start, nextMonth.addDays(-1));
  }

  bool _isIntervalDate(HabitSchedule schedule, LocalDate date) {
    final days = date.daysSince(schedule.anchorDate!);
    return days >= 0 && days % schedule.intervalDays! == 0;
  }

  ScheduleExclusion _habitBoundaryExclusion(Habit habit, LocalDate date) {
    if (date.isBefore(habit.startDate)) {
      return ScheduleExclusion.beforeHabitStart;
    }
    if (habit.endDate case final endDate? when date.isAfter(endDate)) {
      return ScheduleExclusion.afterHabitEnd;
    }
    if (habit.status != HabitStatus.active) {
      return habit.status == HabitStatus.paused
          ? ScheduleExclusion.paused
          : ScheduleExclusion.inactiveHabit;
    }
    return ScheduleExclusion.none;
  }
}
