import 'habit.dart';
import 'habit_schedule.dart';
import 'habit_support_models.dart';
import 'local_date.dart';

final class HabitAggregate {
  const HabitAggregate({required this.habit, required this.schedule});

  final Habit habit;
  final HabitSchedule schedule;
}

abstract interface class HabitRepository {
  Stream<List<HabitAggregate>> watchActive();

  Stream<List<HabitAggregate>> watchAll();

  Stream<List<HabitEntry>> watchEntriesBetween(
    LocalDate startDate,
    LocalDate endDate,
  );

  Stream<List<HabitPausePeriod>> watchPausePeriodsFor(LocalDate date);

  Stream<List<HabitEntry>> watchAllEntries();

  Stream<List<HabitEntry>> watchEntriesForHabit(String habitId);

  Future<List<HabitEntry>> loadEntriesPage({
    required String habitId,
    required int offset,
    required int limit,
  });

  Stream<List<HabitPausePeriod>> watchAllPausePeriods();

  Future<HabitAggregate?> findById(String habitId);

  Future<void> save(HabitAggregate aggregate);

  Future<HabitEntry?> findEntry(String habitId, LocalDate logicalDate);

  Future<void> saveEntry(HabitEntry entry);

  Future<void> deleteEntry(
    String habitId,
    LocalDate logicalDate,
    DateTime changedAt,
  );

  Future<void> pauseHabit(HabitPausePeriod pause, DateTime updatedAt);

  Future<void> resumeHabit(
    String habitId,
    LocalDate resumeDate,
    DateTime updatedAt,
  );

  Future<void> setHabitStatus(
    String habitId,
    HabitStatus status,
    DateTime updatedAt,
  );

  Future<HabitEntry> completeBinary({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required DateTime completedAt,
  });

  Future<HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required DateTime confirmedAt,
  });

  Future<HabitEntry> recordNumeric({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required double value,
    required DateTime recordedAt,
  });
}
