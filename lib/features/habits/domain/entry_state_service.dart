import 'habit_repository.dart';
import 'habit_support_models.dart';
import 'local_date.dart';
import 'schedule_engine.dart';

enum HabitOccurrenceState {
  notScheduled,
  pending,
  partial,
  completed,
  skipped,
  failed,
  missed,
}

abstract interface class EntryStateService {
  HabitOccurrenceState derive({
    required HabitAggregate aggregate,
    required LocalDate date,
    required LocalDate today,
    HabitEntry? entry,
    Iterable<HabitPausePeriod> pauses = const [],
  });
}

final class DefaultEntryStateService implements EntryStateService {
  const DefaultEntryStateService(this.scheduleEngine);

  final ScheduleEngine scheduleEngine;

  @override
  HabitOccurrenceState derive({
    required HabitAggregate aggregate,
    required LocalDate date,
    required LocalDate today,
    HabitEntry? entry,
    Iterable<HabitPausePeriod> pauses = const [],
  }) {
    final schedule = scheduleEngine.evaluate(
      habit: aggregate.habit,
      schedule: aggregate.schedule,
      date: date,
      pausePeriods: pauses,
    );
    if (!schedule.isDue) return HabitOccurrenceState.notScheduled;
    if (entry != null) {
      return switch (entry.status) {
        HabitEntryStatus.completed => HabitOccurrenceState.completed,
        HabitEntryStatus.partial => HabitOccurrenceState.partial,
        HabitEntryStatus.skipped => HabitOccurrenceState.skipped,
        HabitEntryStatus.failed => HabitOccurrenceState.failed,
      };
    }
    return date.isBefore(today)
        ? HabitOccurrenceState.missed
        : HabitOccurrenceState.pending;
  }
}
