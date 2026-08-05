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
}

@immutable
final class ScheduleEvaluation {
  const ScheduleEvaluation({required this.date, required this.exclusion});

  final LocalDate date;
  final ScheduleExclusion exclusion;

  bool get isDue => exclusion == ScheduleExclusion.none;
}

abstract interface class ScheduleEngine {
  ScheduleEvaluation evaluate({
    required Habit habit,
    required HabitSchedule schedule,
    required LocalDate date,
    Iterable<HabitPausePeriod> pausePeriods = const [],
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
      HabitScheduleType.periodQuota => throw UnsupportedError(
        'periodQuota evaluation is not implemented yet',
      ),
    };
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
