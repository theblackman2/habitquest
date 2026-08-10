import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/app_clock.dart';
import '../../habits/application/habit_services.dart';
import '../../habits/domain/habit_models.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../domain/month_calendar.dart';

typedef MonthKey = ({int year, int month});
typedef HistoryRangeKey = ({LocalDate start, LocalDate end});

final monthEntriesProvider = StreamProvider.family<List<HabitEntry>, MonthKey>((
  ref,
  key,
) {
  final first = LocalDate(key.year, key.month, 1);
  final last = _lastDay(key.year, key.month);
  return ref
      .watch(habitRepositoryProvider)
      .watchEntriesBetween(first.addDays(-6), last);
});

final historyPausePeriodsProvider = StreamProvider<List<HabitPausePeriod>>(
  (ref) => ref.watch(habitRepositoryProvider).watchAllPausePeriods(),
);

final historyRangeEntriesProvider =
    StreamProvider.family<List<HabitEntry>, HistoryRangeKey>((ref, key) {
      final firstOfMonth = LocalDate(key.start.year, key.start.month, 1);
      final weekFloor = key.start.addDays(-6);
      final queryStart = firstOfMonth.isBefore(weekFloor)
          ? firstOfMonth
          : weekFloor;
      return ref
          .watch(habitRepositoryProvider)
          .watchEntriesBetween(queryStart, key.end);
    });

final weekCalendarProvider =
    Provider.family<AsyncValue<WeekCalendar>, LocalDate>((ref, startDate) {
      final endDate = startDate.addDays(6);
      final data = _watchHistoryData(ref, (start: startDate, end: endDate));
      return data.whenData(
        (value) => MonthCalendarService().buildWeek(
          startDate: startDate,
          today: value.today,
          habits: value.habits,
          entries: value.entries,
          pausePeriods: value.pauses,
          weekStart: value.preferences.weekStart,
        ),
      );
    });

final historyDayProvider = Provider.family<AsyncValue<HistoryDay>, LocalDate>((
  ref,
  date,
) {
  final data = _watchHistoryData(ref, (start: date, end: date));
  return data.whenData(
    (value) => MonthCalendarService().buildDay(
      date: date,
      today: value.today,
      habits: value.habits,
      entries: value.entries,
      pausePeriods: value.pauses,
      weekStart: value.preferences.weekStart,
    ),
  );
});

final monthCalendarProvider =
    Provider.family<AsyncValue<MonthCalendar>, MonthKey>((ref, key) {
      final habits = ref.watch(allHabitsProvider);
      final entries = ref.watch(monthEntriesProvider(key));
      final pauses = ref.watch(historyPausePeriodsProvider);
      final preferences = ref.watch(habitPreferencesControllerProvider);
      final error =
          habits.error ?? entries.error ?? pauses.error ?? preferences.error;
      if (error != null) {
        return AsyncError(
          error,
          habits.stackTrace ??
              entries.stackTrace ??
              pauses.stackTrace ??
              preferences.stackTrace ??
              StackTrace.current,
        );
      }
      if (!habits.hasValue ||
          !entries.hasValue ||
          !pauses.hasValue ||
          !preferences.hasValue) {
        return const AsyncLoading();
      }
      return AsyncData(
        MonthCalendarService().build(
          year: key.year,
          month: key.month,
          today: LocalDate.fromDateTime(
            ref.watch(appClockProvider).nowUtc().toLocal(),
          ),
          habits: habits.requireValue,
          entries: entries.requireValue,
          pausePeriods: pauses.requireValue,
          weekStart: preferences.requireValue.weekStart,
        ),
      );
    });

final class MonthCalendarService {
  MonthCalendarService({ScheduleEngine? schedules})
    : _schedules = schedules ?? const DefaultScheduleEngine();

  final ScheduleEngine _schedules;

  MonthCalendar build({
    required int year,
    required int month,
    required LocalDate today,
    required Iterable<HabitAggregate> habits,
    required Iterable<HabitEntry> entries,
    required Iterable<HabitPausePeriod> pausePeriods,
    required WeekStart weekStart,
  }) {
    final aggregates = habits.toList(growable: false);
    final allEntries = entries.toList(growable: false);
    final allPauses = pausePeriods.toList(growable: false);
    final last = _lastDay(year, month);
    return MonthCalendar(
      year: year,
      month: month,
      firstWeekday: weekStart == WeekStart.monday
          ? DateTime.monday
          : DateTime.sunday,
      days: [
        for (var day = 1; day <= last.day; day++)
          _summarize(
            date: LocalDate(year, month, day),
            today: today,
            habits: aggregates,
            entries: allEntries,
            pauses: allPauses,
            weekStart: weekStart,
          ),
      ],
    );
  }

  WeekCalendar buildWeek({
    required LocalDate startDate,
    required LocalDate today,
    required Iterable<HabitAggregate> habits,
    required Iterable<HabitEntry> entries,
    required Iterable<HabitPausePeriod> pausePeriods,
    required WeekStart weekStart,
  }) {
    final aggregates = habits.toList(growable: false);
    final allEntries = entries.toList(growable: false);
    final allPauses = pausePeriods.toList(growable: false);
    return WeekCalendar(
      startDate: startDate,
      days: [
        for (var offset = 0; offset < 7; offset++)
          _summarize(
            date: startDate.addDays(offset),
            today: today,
            habits: aggregates,
            entries: allEntries,
            pauses: allPauses,
            weekStart: weekStart,
          ),
      ],
    );
  }

  HistoryDay buildDay({
    required LocalDate date,
    required LocalDate today,
    required Iterable<HabitAggregate> habits,
    required Iterable<HabitEntry> entries,
    required Iterable<HabitPausePeriod> pausePeriods,
    required WeekStart weekStart,
  }) {
    if (date.isAfter(today)) return HistoryDay(date: date, items: const []);
    final allEntries = entries.toList(growable: false);
    final allPauses = pausePeriods.toList(growable: false);
    final items = <HistoryDayItem>[];
    for (final aggregate in habits) {
      final historical = _historicalAggregate(aggregate, date);
      if (historical == null) continue;
      final habitEntries = allEntries
          .where((entry) => entry.habitId == aggregate.habit.id)
          .toList(growable: false);
      final entry = habitEntries
          .where((entry) => entry.logicalDate == date)
          .firstOrNull;
      final evaluation = _schedules.evaluate(
        habit: historical.habit,
        schedule: historical.schedule,
        date: date,
        entries: habitEntries.where(
          (entry) => entry.logicalDate.isBefore(date),
        ),
        pausePeriods: allPauses.where(
          (pause) => pause.habitId == aggregate.habit.id,
        ),
        weekStartWeekday: weekStart == WeekStart.monday
            ? DateTime.monday
            : DateTime.sunday,
      );
      if (evaluation.isDue || entry != null) {
        items.add(HistoryDayItem(aggregate: historical, entry: entry));
      }
    }
    return HistoryDay(date: date, items: items);
  }

  CalendarDaySummary _summarize({
    required LocalDate date,
    required LocalDate today,
    required List<HabitAggregate> habits,
    required List<HabitEntry> entries,
    required List<HabitPausePeriod> pauses,
    required WeekStart weekStart,
  }) {
    if (date.isAfter(today)) {
      return CalendarDaySummary(
        date: date,
        scheduled: 0,
        completed: 0,
        completedEquivalent: 0,
      );
    }
    var scheduled = 0;
    var completed = 0;
    var equivalent = 0.0;
    for (final aggregate in habits) {
      final historical = _historicalAggregate(aggregate, date);
      if (historical == null) continue;
      final habitEntries = entries
          .where((entry) => entry.habitId == aggregate.habit.id)
          .toList(growable: false);
      final entry = habitEntries
          .where((entry) => entry.logicalDate == date)
          .firstOrNull;
      if (entry?.status == HabitEntryStatus.skipped) continue;
      final priorEntries = habitEntries.where(
        (entry) => entry.logicalDate.isBefore(date),
      );
      final evaluation = _schedules.evaluate(
        habit: historical.habit,
        schedule: historical.schedule,
        date: date,
        entries: priorEntries,
        pausePeriods: pauses.where(
          (pause) => pause.habitId == aggregate.habit.id,
        ),
        weekStartWeekday: weekStart == WeekStart.monday
            ? DateTime.monday
            : DateTime.sunday,
      );
      if (!evaluation.isDue) continue;
      scheduled++;
      if (entry?.status == HabitEntryStatus.completed) {
        completed++;
        equivalent++;
      } else if (entry?.status == HabitEntryStatus.partial) {
        equivalent += _partialFraction(historical.habit, entry!);
      }
    }
    return CalendarDaySummary(
      date: date,
      scheduled: scheduled,
      completed: completed,
      completedEquivalent: equivalent,
    );
  }

  HabitAggregate? _historicalAggregate(
    HabitAggregate aggregate,
    LocalDate date,
  ) {
    final habit = aggregate.habit;
    final archivedDate = habit.archivedAt == null
        ? null
        : LocalDate.fromDateTime(habit.archivedAt!.toLocal());
    final deletedDate = habit.deletedAt == null
        ? null
        : LocalDate.fromDateTime(habit.deletedAt!.toLocal());
    if (archivedDate != null && date.isAfter(archivedDate)) return null;
    if (deletedDate != null && date.isAfter(deletedDate)) return null;
    if (habit.status == HabitStatus.active) return aggregate;
    return HabitAggregate(
      habit: habit.copyWith(status: HabitStatus.active),
      schedule: aggregate.schedule,
    );
  }

  double _partialFraction(Habit habit, HabitEntry entry) =>
      switch (habit.type) {
        HabitType.numeric =>
          ((entry.numericValue ?? 0) / habit.targetValue!).clamp(0, 1),
        HabitType.timed =>
          ((entry.durationSeconds ?? 0) / habit.targetValue!).clamp(0, 1),
        HabitType.binary || HabitType.avoidance => 0,
      };
}

typedef _HistoryData = ({
  LocalDate today,
  List<HabitAggregate> habits,
  List<HabitEntry> entries,
  List<HabitPausePeriod> pauses,
  HabitPreferences preferences,
});

AsyncValue<_HistoryData> _watchHistoryData(Ref ref, HistoryRangeKey range) {
  final habits = ref.watch(allHabitsProvider);
  final entries = ref.watch(historyRangeEntriesProvider(range));
  final pauses = ref.watch(historyPausePeriodsProvider);
  final preferences = ref.watch(habitPreferencesControllerProvider);
  final error =
      habits.error ?? entries.error ?? pauses.error ?? preferences.error;
  if (error != null) {
    return AsyncError(
      error,
      habits.stackTrace ??
          entries.stackTrace ??
          pauses.stackTrace ??
          preferences.stackTrace ??
          StackTrace.current,
    );
  }
  if (!habits.hasValue ||
      !entries.hasValue ||
      !pauses.hasValue ||
      !preferences.hasValue) {
    return const AsyncLoading();
  }
  return AsyncData((
    today: LocalDate.fromDateTime(
      ref.watch(appClockProvider).nowUtc().toLocal(),
    ),
    habits: habits.requireValue,
    entries: entries.requireValue,
    pauses: pauses.requireValue,
    preferences: preferences.requireValue,
  ));
}

LocalDate _lastDay(int year, int month) {
  final next = month == 12
      ? LocalDate(year + 1, 1, 1)
      : LocalDate(year, month + 1, 1);
  return next.addDays(-1);
}
