import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/app_clock.dart';
import '../../habits/application/habit_services.dart';
import '../../habits/domain/habit_models.dart';
import '../../gamification/domain/streak_service.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../domain/today_dashboard.dart';

final currentLocalDateTimeProvider = Provider<DateTime>(
  (ref) => ref.watch(appClockProvider).nowUtc().toLocal(),
);

final todayEntriesProvider = StreamProvider.family<List<HabitEntry>, LocalDate>(
  (ref, date) {
    final firstOfMonth = LocalDate(date.year, date.month, 1);
    final weekFloor = date.addDays(-6);
    final startDate = firstOfMonth.isBefore(weekFloor)
        ? firstOfMonth
        : weekFloor;
    return ref
        .watch(habitRepositoryProvider)
        .watchEntriesBetween(startDate, date);
  },
);

final todayPausePeriodsProvider =
    StreamProvider.family<List<HabitPausePeriod>, LocalDate>(
      (ref, date) =>
          ref.watch(habitRepositoryProvider).watchPausePeriodsFor(date),
    );

final streakEntriesProvider = StreamProvider<List<HabitEntry>>(
  (ref) => ref.watch(habitRepositoryProvider).watchAllEntries(),
);

final streakPausePeriodsProvider = StreamProvider<List<HabitPausePeriod>>(
  (ref) => ref.watch(habitRepositoryProvider).watchAllPausePeriods(),
);

final todayDashboardProvider = Provider<AsyncValue<TodayDashboard>>((ref) {
  final localNow = ref.watch(currentLocalDateTimeProvider);
  final date = LocalDate.fromDateTime(localNow);
  final habits = ref.watch(activeHabitsProvider);
  final entries = ref.watch(todayEntriesProvider(date));
  final pauses = ref.watch(todayPausePeriodsProvider(date));
  final streakEntries = ref.watch(streakEntriesProvider);
  final streakPauses = ref.watch(streakPausePeriodsProvider);
  final preferences = ref.watch(habitPreferencesControllerProvider);

  final error =
      habits.error ??
      entries.error ??
      pauses.error ??
      streakEntries.error ??
      streakPauses.error ??
      preferences.error;
  if (error != null) {
    return AsyncError(
      error,
      habits.stackTrace ??
          entries.stackTrace ??
          pauses.stackTrace ??
          streakEntries.stackTrace ??
          streakPauses.stackTrace ??
          preferences.stackTrace ??
          StackTrace.current,
    );
  }
  if (!habits.hasValue ||
      !entries.hasValue ||
      !pauses.hasValue ||
      !streakEntries.hasValue ||
      !streakPauses.hasValue ||
      !preferences.hasValue) {
    return const AsyncLoading();
  }

  return AsyncData(
    TodayDashboardService().build(
      date: date,
      habits: habits.requireValue,
      entries: entries.requireValue,
      pausePeriods: pauses.requireValue,
      streakEntries: streakEntries.requireValue,
      allPausePeriods: streakPauses.requireValue,
      weekStart: preferences.requireValue.weekStart,
    ),
  );
});

final class TodayDashboardService {
  TodayDashboardService({
    ScheduleEngine? scheduleEngine,
    StreakService? streakService,
  }) : _scheduleEngine = scheduleEngine ?? const DefaultScheduleEngine(),
       _streakService = streakService ?? StreakService();

  final ScheduleEngine _scheduleEngine;
  final StreakService _streakService;

  TodayDashboard build({
    required LocalDate date,
    required Iterable<HabitAggregate> habits,
    required Iterable<HabitEntry> entries,
    required Iterable<HabitPausePeriod> pausePeriods,
    required WeekStart weekStart,
    Iterable<HabitEntry>? streakEntries,
    Iterable<HabitPausePeriod>? allPausePeriods,
  }) {
    final activeHabits = habits.toList();
    final currentEntries = entries.toList(growable: false);
    final currentPauses = pausePeriods.toList(growable: false);
    final entriesByHabit = _groupByHabit(currentEntries);
    final pausesByHabit = _groupPausesByHabit(currentPauses);
    final historyEntries = _groupByHabit(streakEntries ?? currentEntries);
    final historyPauses = _groupPausesByHabit(allPausePeriods ?? currentPauses);
    final sections = {
      for (final section in TodaySection.values) section: <TodayHabitItem>[],
    };
    for (final aggregate in activeHabits) {
      final habitId = aggregate.habit.id;
      final habitEntries = entriesByHabit[habitId] ?? const <HabitEntry>[];
      final habitPauses = pausesByHabit[habitId] ?? const <HabitPausePeriod>[];
      final todayEntry = habitEntries
          .where((entry) => entry.logicalDate == date)
          .firstOrNull;
      final evaluation = _scheduleEngine.evaluate(
        habit: aggregate.habit,
        schedule: aggregate.schedule,
        date: date,
        entries: habitEntries,
        pausePeriods: habitPauses,
        weekStartWeekday: weekStart == WeekStart.monday
            ? DateTime.monday
            : DateTime.sunday,
      );
      final completedQuotaToday =
          evaluation.exclusion == ScheduleExclusion.quotaMet &&
          todayEntry?.status == HabitEntryStatus.completed;
      if (!evaluation.isDue && !completedQuotaToday) continue;
      sections[_sectionFor(aggregate.schedule.preferredMinuteOfDay)]!.add(
        TodayHabitItem(
          aggregate: aggregate,
          entry: todayEntry,
          streak: _streakService.habitStreak(
            aggregate: aggregate,
            today: date,
            entries: historyEntries[habitId] ?? const <HabitEntry>[],
            pausePeriods: historyPauses[habitId] ?? const <HabitPausePeriod>[],
            weekStart: weekStart,
          ),
        ),
      );
    }
    return TodayDashboard(
      date: date,
      sections: sections,
      perfectDayStreak: _streakService.perfectDayStreak(
        habits: activeHabits,
        today: date,
        entries: historyEntries.values.expand((values) => values),
        pausePeriods: historyPauses.values.expand((values) => values),
        weekStart: weekStart,
      ),
    );
  }

  Map<String, List<HabitEntry>> _groupByHabit(Iterable<HabitEntry> entries) {
    final grouped = <String, List<HabitEntry>>{};
    for (final entry in entries) {
      (grouped[entry.habitId] ??= []).add(entry);
    }
    return grouped;
  }

  Map<String, List<HabitPausePeriod>> _groupPausesByHabit(
    Iterable<HabitPausePeriod> pauses,
  ) {
    final grouped = <String, List<HabitPausePeriod>>{};
    for (final pause in pauses) {
      (grouped[pause.habitId] ??= []).add(pause);
    }
    return grouped;
  }

  TodaySection _sectionFor(int? minuteOfDay) {
    if (minuteOfDay == null) return TodaySection.anytime;
    if (minuteOfDay < 12 * 60) return TodaySection.morning;
    if (minuteOfDay < 17 * 60) return TodaySection.afternoon;
    return TodaySection.evening;
  }
}
