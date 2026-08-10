import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../habits/application/habit_services.dart';
import '../../habits/domain/habit_models.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../../gamification/domain/streak_service.dart';
import '../domain/habit_history.dart';
import 'month_calendar_service.dart';

final habitHistoryEntriesProvider =
    StreamProvider.family<List<HabitEntry>, String>((ref, habitId) {
      return ref.watch(habitRepositoryProvider).watchEntriesForHabit(habitId);
    });

typedef HabitEntryPageKey = ({String habitId, int offset, int limit});

final habitEntryPageProvider =
    FutureProvider.family<List<HabitEntry>, HabitEntryPageKey>((ref, key) {
      return ref
          .watch(habitRepositoryProvider)
          .loadEntriesPage(
            habitId: key.habitId,
            offset: key.offset,
            limit: key.limit,
          );
    });

final habitHistoryProvider = Provider.family<AsyncValue<HabitHistory?>, String>(
  (ref, habitId) {
    final aggregate = ref.watch(habitByIdProvider(habitId));
    final entries = ref.watch(habitHistoryEntriesProvider(habitId));
    final pauses = ref.watch(historyPausePeriodsProvider);
    final preferences = ref.watch(habitPreferencesControllerProvider);
    final error =
        aggregate.error ?? entries.error ?? pauses.error ?? preferences.error;
    if (error != null) {
      return AsyncError(
        error,
        aggregate.stackTrace ??
            entries.stackTrace ??
            pauses.stackTrace ??
            preferences.stackTrace ??
            StackTrace.current,
      );
    }
    if (!aggregate.hasValue ||
        !entries.hasValue ||
        !pauses.hasValue ||
        !preferences.hasValue) {
      return const AsyncLoading();
    }
    final habit = aggregate.requireValue;
    if (habit == null) return const AsyncData(null);
    return AsyncData(
      HabitHistoryService().build(
        aggregate: habit,
        today: ref.watch(currentLocalDateProvider),
        entries: entries.requireValue,
        pausePeriods: pauses.requireValue.where(
          (pause) => pause.habitId == habitId,
        ),
        weekStart: preferences.requireValue.weekStart,
      ),
    );
  },
);

final class HabitHistoryService {
  HabitHistoryService({ScheduleEngine? schedules, StreakService? streaks})
    : _schedules = schedules ?? const DefaultScheduleEngine(),
      _streaks = streaks ?? StreakService();

  final ScheduleEngine _schedules;
  final StreakService _streaks;

  HabitHistory build({
    required HabitAggregate aggregate,
    required LocalDate today,
    required Iterable<HabitEntry> entries,
    required Iterable<HabitPausePeriod> pausePeriods,
    required WeekStart weekStart,
  }) {
    final habitEntries = entries.toList(growable: false)
      ..sort((a, b) => b.logicalDate.compareTo(a.logicalDate));
    final pauses = pausePeriods.toList(growable: false);
    final firstWeekday = weekStart == WeekStart.monday
        ? DateTime.monday
        : DateTime.sunday;
    final endOfWeek = today.addDays((firstWeekday + 6 - today.weekday + 7) % 7);
    final startDate = endOfWeek.addDays(-83);
    final days = [
      for (var offset = 0; offset < 84; offset++)
        _day(
          aggregate: aggregate,
          date: startDate.addDays(offset),
          today: today,
          entries: habitEntries,
          pauses: pauses,
          firstWeekday: firstWeekday,
        ),
    ];
    return HabitHistory(
      aggregate: aggregate,
      firstWeekday: firstWeekday,
      entries: habitEntries,
      days: days,
      statistics: HabitStatistics(
        totalCompletions: habitEntries
            .where((entry) => entry.status == HabitEntryStatus.completed)
            .length,
        completionPercentage: _completionPercentage(aggregate.habit, days),
        currentStreak: _streaks.habitStreak(
          aggregate: aggregate,
          today: today,
          entries: habitEntries,
          pausePeriods: pauses,
          weekStart: weekStart,
        ),
      ),
    );
  }

  int _completionPercentage(Habit habit, List<HabitHeatmapDay> days) {
    var earned = 0.0;
    var scheduled = 0;
    for (final day in days) {
      switch (day.state) {
        case HabitHeatmapState.completed:
          scheduled++;
          earned++;
        case HabitHeatmapState.partial:
          scheduled++;
          final entry = day.entry!;
          earned += switch (habit.type) {
            HabitType.numeric =>
              ((entry.numericValue ?? 0) / habit.targetValue!).clamp(0, 1),
            HabitType.timed =>
              ((entry.durationSeconds ?? 0) / habit.targetValue!).clamp(0, 1),
            HabitType.binary || HabitType.avoidance => 0,
          };
        case HabitHeatmapState.missed:
          scheduled++;
        case HabitHeatmapState.unscheduled ||
            HabitHeatmapState.skipped ||
            HabitHeatmapState.paused:
          break;
      }
    }
    return scheduled == 0 ? 0 : ((earned / scheduled) * 100).round();
  }

  HabitHeatmapDay _day({
    required HabitAggregate aggregate,
    required LocalDate date,
    required LocalDate today,
    required List<HabitEntry> entries,
    required List<HabitPausePeriod> pauses,
    required int firstWeekday,
  }) {
    if (date.isAfter(today)) {
      return HabitHeatmapDay(date: date, state: HabitHeatmapState.unscheduled);
    }
    final entry = entries
        .where((value) => value.logicalDate == date)
        .firstOrNull;
    if (entry != null) {
      return HabitHeatmapDay(
        date: date,
        entry: entry,
        state: switch (entry.status) {
          HabitEntryStatus.completed => HabitHeatmapState.completed,
          HabitEntryStatus.partial => HabitHeatmapState.partial,
          HabitEntryStatus.skipped => HabitHeatmapState.skipped,
          HabitEntryStatus.failed => HabitHeatmapState.missed,
        },
      );
    }
    if (pauses.any((pause) => pause.contains(date))) {
      return HabitHeatmapDay(date: date, state: HabitHeatmapState.paused);
    }
    final historical = _historicalAggregate(aggregate, date);
    if (historical == null) {
      return HabitHeatmapDay(date: date, state: HabitHeatmapState.unscheduled);
    }
    final evaluation = _schedules.evaluate(
      habit: historical.habit,
      schedule: historical.schedule,
      date: date,
      entries: entries.where((entry) => entry.logicalDate.isBefore(date)),
      pausePeriods: pauses,
      weekStartWeekday: firstWeekday,
    );
    return HabitHeatmapDay(
      date: date,
      state: evaluation.isDue
          ? HabitHeatmapState.missed
          : HabitHeatmapState.unscheduled,
    );
  }

  HabitAggregate? _historicalAggregate(
    HabitAggregate aggregate,
    LocalDate date,
  ) {
    final habit = aggregate.habit;
    final archived = habit.archivedAt == null
        ? null
        : LocalDate.fromDateTime(habit.archivedAt!.toLocal());
    final deleted = habit.deletedAt == null
        ? null
        : LocalDate.fromDateTime(habit.deletedAt!.toLocal());
    if (archived != null && date.isAfter(archived)) return null;
    if (deleted != null && date.isAfter(deleted)) return null;
    if (habit.status == HabitStatus.active) return aggregate;
    return HabitAggregate(
      habit: habit.copyWith(status: HabitStatus.active),
      schedule: aggregate.schedule,
    );
  }
}
