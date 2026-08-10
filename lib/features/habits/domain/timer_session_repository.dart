import 'habit_support_models.dart';
import 'local_date.dart';

abstract interface class TimerSessionRepository {
  Stream<HabitTimerSession?> watchActive(String habitId);

  Future<HabitTimerSession?> findActive(String habitId);

  Future<void> save(HabitTimerSession session);

  Future<HabitEntry> finish({
    required HabitTimerSession session,
    required String entryId,
    required LocalDate logicalDate,
    required int targetSeconds,
    required DateTime finishedAt,
  });
}
