import 'package:flutter/foundation.dart';

import 'domain_validation.dart';
import 'local_date.dart';

@immutable
final class HabitCategory {
  HabitCategory({
    required this.id,
    required this.iconCode,
    required this.colorValue,
    required this.isSystem,
    required this.createdAt,
    required this.updatedAt,
    this.nameKey,
    this.customName,
  }) {
    requireDomainId(id, 'id');
    requireUtcTimestamp(createdAt, 'createdAt');
    requireUtcTimestamp(updatedAt, 'updatedAt');
    if ((nameKey == null) == (customName == null)) {
      throw ArgumentError('Provide exactly one localized key or custom name');
    }
    if (isSystem && nameKey == null) {
      throw ArgumentError('System categories require a localized name key');
    }
  }

  final String id;
  final String? nameKey;
  final String? customName;
  final String iconCode;
  final int colorValue;
  final bool isSystem;
  final DateTime createdAt;
  final DateTime updatedAt;
}

@immutable
final class HabitPausePeriod {
  HabitPausePeriod({
    required this.id,
    required this.habitId,
    required this.startDate,
    required this.createdAt,
    this.endDate,
  }) {
    requireDomainId(id, 'id');
    requireDomainId(habitId, 'habitId');
    requireUtcTimestamp(createdAt, 'createdAt');
    if (endDate != null && endDate!.isBefore(startDate)) {
      throw ArgumentError.value(endDate, 'endDate', 'Must not precede start');
    }
  }

  final String id;
  final String habitId;
  final LocalDate startDate;
  final LocalDate? endDate;
  final DateTime createdAt;

  bool contains(LocalDate date) {
    return !date.isBefore(startDate) &&
        (endDate == null || !date.isAfter(endDate!));
  }
}

enum HabitEntryStatus { completed, partial, skipped, failed }

@immutable
final class HabitEntry {
  HabitEntry({
    required this.id,
    required this.habitId,
    required this.logicalDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.numericValue,
    this.durationSeconds,
    this.note,
    this.completedAt,
  }) {
    requireDomainId(id, 'id');
    requireDomainId(habitId, 'habitId');
    requireUtcTimestamp(createdAt, 'createdAt');
    requireUtcTimestamp(updatedAt, 'updatedAt');
    if (completedAt != null) {
      requireUtcTimestamp(completedAt!, 'completedAt');
    }
    if (numericValue != null && numericValue! < 0) {
      throw ArgumentError.value(
        numericValue,
        'numericValue',
        'Cannot be negative',
      );
    }
    if (durationSeconds != null && durationSeconds! < 0) {
      throw ArgumentError.value(
        durationSeconds,
        'durationSeconds',
        'Cannot be negative',
      );
    }
  }

  final String id;
  final String habitId;
  final LocalDate logicalDate;
  final HabitEntryStatus status;
  final double? numericValue;
  final int? durationSeconds;
  final String? note;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
}

enum ReminderType { habit, dailySummary }

@immutable
final class HabitReminder {
  HabitReminder({
    required this.id,
    required this.type,
    required this.minuteOfDay,
    required this.notificationId,
    required this.createdAt,
    required this.updatedAt,
    this.habitId,
    this.enabled = true,
    this.title,
    this.sound,
    this.vibration = true,
    this.snoozeMinutes,
  }) {
    requireDomainId(id, 'id');
    requireUtcTimestamp(createdAt, 'createdAt');
    requireUtcTimestamp(updatedAt, 'updatedAt');
    if (type == ReminderType.habit && habitId == null) {
      throw ArgumentError('Habit reminders require a habit id');
    }
    if (minuteOfDay < 0 || minuteOfDay >= 24 * 60) {
      throw ArgumentError.value(minuteOfDay, 'minuteOfDay', 'Must be 0-1439');
    }
    if (snoozeMinutes != null && snoozeMinutes! < 1) {
      throw ArgumentError.value(
        snoozeMinutes,
        'snoozeMinutes',
        'Must be positive',
      );
    }
  }

  final String id;
  final String? habitId;
  final ReminderType type;
  final int minuteOfDay;
  final bool enabled;
  final int notificationId;
  final String? title;
  final String? sound;
  final bool vibration;
  final int? snoozeMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
}

enum TimerSessionStatus { running, paused, completed, cancelled }

@immutable
final class HabitTimerSession {
  HabitTimerSession({
    required this.id,
    required this.habitId,
    required this.startedAt,
    required this.accumulatedSeconds,
    required this.status,
    this.entryId,
    this.pausedAt,
  }) {
    requireDomainId(id, 'id');
    requireDomainId(habitId, 'habitId');
    requireUtcTimestamp(startedAt, 'startedAt');
    if (pausedAt != null) requireUtcTimestamp(pausedAt!, 'pausedAt');
    if (accumulatedSeconds < 0) {
      throw ArgumentError.value(
        accumulatedSeconds,
        'accumulatedSeconds',
        'Cannot be negative',
      );
    }
    if (status == TimerSessionStatus.paused && pausedAt == null) {
      throw ArgumentError('Paused sessions require pausedAt');
    }
    if (status == TimerSessionStatus.running && pausedAt != null) {
      throw ArgumentError('Running sessions cannot have pausedAt');
    }
  }

  final String id;
  final String habitId;
  final String? entryId;
  final DateTime startedAt;
  final DateTime? pausedAt;
  final int accumulatedSeconds;
  final TimerSessionStatus status;

  int elapsedSecondsAt(DateTime instant) {
    requireUtcTimestamp(instant, 'instant');
    if (status != TimerSessionStatus.running) return accumulatedSeconds;
    final liveSeconds = instant.difference(startedAt).inSeconds;
    return accumulatedSeconds + (liveSeconds < 0 ? 0 : liveSeconds);
  }
}
