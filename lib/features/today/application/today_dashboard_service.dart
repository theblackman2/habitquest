import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/app_clock.dart';
import '../../habits/application/habit_services.dart';
import '../../habits/domain/habit_models.dart';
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

final todayDashboardProvider = Provider<AsyncValue<TodayDashboard>>((ref) {
  final localNow = ref.watch(currentLocalDateTimeProvider);
  final date = LocalDate.fromDateTime(localNow);
  final habits = ref.watch(activeHabitsProvider);
  final entries = ref.watch(todayEntriesProvider(date));
  final pauses = ref.watch(todayPausePeriodsProvider(date));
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
    TodayDashboardService().build(
      date: date,
      habits: habits.requireValue,
      entries: entries.requireValue,
      pausePeriods: pauses.requireValue,
      weekStart: preferences.requireValue.weekStart,
    ),
  );
});

final class TodayDashboardService {
  TodayDashboardService({ScheduleEngine? scheduleEngine})
    : _scheduleEngine = scheduleEngine ?? const DefaultScheduleEngine();

  final ScheduleEngine _scheduleEngine;

  TodayDashboard build({
    required LocalDate date,
    required Iterable<HabitAggregate> habits,
    required Iterable<HabitEntry> entries,
    required Iterable<HabitPausePeriod> pausePeriods,
    required WeekStart weekStart,
  }) {
    final sections = {
      for (final section in TodaySection.values) section: <TodayHabitItem>[],
    };
    for (final aggregate in habits) {
      final habitEntries = entries.where(
        (entry) => entry.habitId == aggregate.habit.id,
      );
      final habitPauses = pausePeriods.where(
        (pause) => pause.habitId == aggregate.habit.id,
      );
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
        TodayHabitItem(aggregate: aggregate, entry: todayEntry),
      );
    }
    return TodayDashboard(date: date, sections: sections);
  }

  TodaySection _sectionFor(int? minuteOfDay) {
    if (minuteOfDay == null) return TodaySection.anytime;
    if (minuteOfDay < 12 * 60) return TodaySection.morning;
    if (minuteOfDay < 17 * 60) return TodaySection.afternoon;
    return TodaySection.evening;
  }
}
