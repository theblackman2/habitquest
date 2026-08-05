import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'domain_validation.dart';
import 'local_date.dart';

enum HabitScheduleType {
  daily,
  selectedDays,
  weekdays,
  weekends,
  interval,
  specificDates,
  periodQuota,
}

enum SchedulePeriod { week, month }

@immutable
final class HabitSchedule {
  HabitSchedule._({
    required this.id,
    required this.habitId,
    required this.type,
    required this.timezoneId,
    required Set<int> weekdays,
    required Set<LocalDate> dates,
    this.intervalDays,
    this.anchorDate,
    this.timesPerPeriod,
    this.period,
    this.preferredMinuteOfDay,
  }) : weekdays = UnmodifiableSetView(weekdays),
       dates = UnmodifiableSetView(dates) {
    requireDomainId(id, 'id');
    requireDomainId(habitId, 'habitId');
    requireDomainId(timezoneId, 'timezoneId');
    if (preferredMinuteOfDay != null &&
        (preferredMinuteOfDay! < 0 || preferredMinuteOfDay! >= 24 * 60)) {
      throw ArgumentError.value(
        preferredMinuteOfDay,
        'preferredMinuteOfDay',
        'Must be between 0 and 1439',
      );
    }
    if (this.weekdays.any((day) => day < 1 || day > 7)) {
      throw ArgumentError.value(this.weekdays, 'weekdays', 'Use ISO days 1-7');
    }
  }

  factory HabitSchedule.daily({
    required String id,
    required String habitId,
    required String timezoneId,
    int? preferredMinuteOfDay,
  }) => HabitSchedule._(
    id: id,
    habitId: habitId,
    type: HabitScheduleType.daily,
    timezoneId: timezoneId,
    weekdays: const {},
    dates: const {},
    preferredMinuteOfDay: preferredMinuteOfDay,
  );

  factory HabitSchedule.selectedDays({
    required String id,
    required String habitId,
    required String timezoneId,
    required Set<int> weekdays,
    int? preferredMinuteOfDay,
  }) {
    if (weekdays.isEmpty) {
      throw ArgumentError.value(
        weekdays,
        'weekdays',
        'Select at least one day',
      );
    }
    return HabitSchedule._(
      id: id,
      habitId: habitId,
      type: HabitScheduleType.selectedDays,
      timezoneId: timezoneId,
      weekdays: weekdays,
      dates: const {},
      preferredMinuteOfDay: preferredMinuteOfDay,
    );
  }

  factory HabitSchedule.weekdays({
    required String id,
    required String habitId,
    required String timezoneId,
  }) => HabitSchedule._(
    id: id,
    habitId: habitId,
    type: HabitScheduleType.weekdays,
    timezoneId: timezoneId,
    weekdays: const {1, 2, 3, 4, 5},
    dates: const {},
  );

  factory HabitSchedule.weekends({
    required String id,
    required String habitId,
    required String timezoneId,
  }) => HabitSchedule._(
    id: id,
    habitId: habitId,
    type: HabitScheduleType.weekends,
    timezoneId: timezoneId,
    weekdays: const {6, 7},
    dates: const {},
  );

  factory HabitSchedule.interval({
    required String id,
    required String habitId,
    required String timezoneId,
    required int intervalDays,
    required LocalDate anchorDate,
  }) {
    if (intervalDays < 1) {
      throw ArgumentError.value(
        intervalDays,
        'intervalDays',
        'Must be positive',
      );
    }
    return HabitSchedule._(
      id: id,
      habitId: habitId,
      type: HabitScheduleType.interval,
      timezoneId: timezoneId,
      weekdays: const {},
      dates: const {},
      intervalDays: intervalDays,
      anchorDate: anchorDate,
    );
  }

  factory HabitSchedule.specificDates({
    required String id,
    required String habitId,
    required String timezoneId,
    required Set<LocalDate> dates,
  }) {
    if (dates.isEmpty) {
      throw ArgumentError.value(dates, 'dates', 'Provide at least one date');
    }
    return HabitSchedule._(
      id: id,
      habitId: habitId,
      type: HabitScheduleType.specificDates,
      timezoneId: timezoneId,
      weekdays: const {},
      dates: dates,
    );
  }

  factory HabitSchedule.periodQuota({
    required String id,
    required String habitId,
    required String timezoneId,
    required int timesPerPeriod,
    required SchedulePeriod period,
  }) {
    if (timesPerPeriod < 1) {
      throw ArgumentError.value(
        timesPerPeriod,
        'timesPerPeriod',
        'Must be positive',
      );
    }
    return HabitSchedule._(
      id: id,
      habitId: habitId,
      type: HabitScheduleType.periodQuota,
      timezoneId: timezoneId,
      weekdays: const {},
      dates: const {},
      timesPerPeriod: timesPerPeriod,
      period: period,
    );
  }

  final String id;
  final String habitId;
  final HabitScheduleType type;
  final String timezoneId;
  final Set<int> weekdays;
  final Set<LocalDate> dates;
  final int? intervalDays;
  final LocalDate? anchorDate;
  final int? timesPerPeriod;
  final SchedulePeriod? period;
  final int? preferredMinuteOfDay;
}
