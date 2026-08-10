import '../../../core/time/app_clock.dart';
import '../../habits/domain/habit_models.dart';
import '../../today/domain/today_dashboard.dart';
import '../domain/widget_snapshot.dart';

final class WidgetSnapshotFactory {
  const WidgetSnapshotFactory(this.clock);

  final AppClock clock;

  WidgetSnapshotBundle build(TodayDashboard dashboard) {
    final summary = dashboard.completion;
    return WidgetSnapshotBundle(
      generatedAtUtc: clock.nowUtc(),
      daily: DailyProgressWidgetSnapshot(
        logicalDate: dashboard.date.toIso8601String(),
        completedHabits: summary.completedHabits,
        totalHabits: summary.totalScheduled,
        percentage: summary.percentage,
      ),
      habits: dashboard.sections.values
          .expand((items) => items)
          .map(_habitSnapshot)
          .toList(growable: false),
    );
  }

  HabitWidgetSnapshot _habitSnapshot(TodayHabitItem item) {
    final habit = item.aggregate.habit;
    final entry = item.entry;
    final state = switch (entry?.status) {
      null => WidgetHabitState.pending,
      HabitEntryStatus.completed => WidgetHabitState.completed,
      HabitEntryStatus.partial => WidgetHabitState.partial,
      HabitEntryStatus.skipped => WidgetHabitState.skipped,
      HabitEntryStatus.failed => WidgetHabitState.failed,
    };
    final progress = (switch ((habit.type, entry?.status)) {
      (_, HabitEntryStatus.completed) => 1.0,
      (HabitType.numeric, HabitEntryStatus.partial) =>
        ((entry?.numericValue ?? 0) / habit.targetValue!).clamp(0, 1),
      (HabitType.timed, HabitEntryStatus.partial) =>
        ((entry?.durationSeconds ?? 0) / habit.targetValue!).clamp(0, 1),
      _ => 0.0,
    }).toDouble();
    final supportsDirectCompletion =
        habit.type == HabitType.binary || habit.type == HabitType.avoidance;
    return HabitWidgetSnapshot(
      habitId: habit.id,
      title: habit.name,
      iconCode: habit.iconCode,
      colorValue: habit.colorValue,
      state: state,
      progress: progress,
      streak: item.streak.count,
      openRoute: '/habit/${habit.id}',
      completeRoute: supportsDirectCompletion ? '/complete/${habit.id}' : null,
    );
  }
}
