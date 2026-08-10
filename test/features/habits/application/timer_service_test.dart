import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/ids/id_generator.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:habitquest/features/habits/application/timer_service.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';

void main() {
  test('pause, resume, and recovery preserve elapsed duration', () async {
    final clock = _MutableClock(DateTime.utc(2026, 8, 5, 8));
    final sessions = _MemoryTimerRepository();
    final service = DefaultTimerService(
      habits: _TimedHabitRepository(),
      sessions: sessions,
      scheduleEngine: const DefaultScheduleEngine(),
      clock: clock,
      ids: _Ids(),
    );

    await service.start(habitId: 'habit-1', logicalDate: LocalDate(2026, 8, 5));
    clock.instant = DateTime.utc(2026, 8, 5, 8, 0, 30);
    final paused = await service.pause('habit-1');
    expect(paused.accumulatedSeconds, 30);

    clock.instant = DateTime.utc(2026, 8, 5, 9);
    await service.resume('habit-1');
    clock.instant = DateTime.utc(2026, 8, 5, 9, 0, 45);
    final recovered = await service.recover('habit-1');
    expect(recovered?.elapsedSeconds, 75);

    final entry = await service.finish(
      habitId: 'habit-1',
      logicalDate: LocalDate(2026, 8, 5),
    );
    expect(entry.status, HabitEntryStatus.completed);
    expect(entry.durationSeconds, 75);
  });
}

final class _MutableClock implements AppClock {
  _MutableClock(this.instant);
  DateTime instant;
  @override
  DateTime nowUtc() => instant;
}

final class _Ids implements IdGenerator {
  int value = 0;
  @override
  String next() => 'id-${++value}';
}

final class _MemoryTimerRepository implements TimerSessionRepository {
  HabitTimerSession? active;
  @override
  Future<HabitTimerSession?> findActive(String habitId) async => active;
  @override
  Future<void> save(HabitTimerSession session) async => active = session;
  @override
  Stream<HabitTimerSession?> watchActive(String habitId) =>
      Stream.value(active);
  @override
  Future<HabitEntry> finish({
    required HabitTimerSession session,
    required String entryId,
    required LocalDate logicalDate,
    required int targetSeconds,
    required DateTime finishedAt,
  }) async {
    active = null;
    return HabitEntry(
      id: entryId,
      habitId: session.habitId,
      logicalDate: logicalDate,
      status: session.accumulatedSeconds >= targetSeconds
          ? HabitEntryStatus.completed
          : HabitEntryStatus.partial,
      durationSeconds: session.accumulatedSeconds,
      completedAt: finishedAt,
      createdAt: finishedAt,
      updatedAt: finishedAt,
    );
  }
}

final class _TimedHabitRepository implements HabitRepository {
  @override
  Future<void> pauseHabit(HabitPausePeriod pause, DateTime updatedAt) async {}
  @override
  Future<void> resumeHabit(
    String habitId,
    LocalDate resumeDate,
    DateTime updatedAt,
  ) async {}
  @override
  Future<void> setHabitStatus(
    String habitId,
    HabitStatus status,
    DateTime updatedAt,
  ) async {}
  @override
  Future<void> deleteEntry(
    String habitId,
    LocalDate logicalDate,
    DateTime changedAt,
  ) async {}
  @override
  Future<HabitEntry?> findEntry(String habitId, LocalDate logicalDate) async =>
      null;
  @override
  Future<void> saveEntry(HabitEntry entry) async {}
  @override
  Future<HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required DateTime confirmedAt,
  }) => throw UnimplementedError();
  @override
  Future<HabitAggregate?> findById(String habitId) async => _aggregate();
  @override
  Stream<List<HabitAggregate>> watchActive() => Stream.value([_aggregate()]);
  @override
  Stream<List<HabitAggregate>> watchAll() => watchActive();
  @override
  Stream<List<HabitEntry>> watchEntriesBetween(
    LocalDate startDate,
    LocalDate endDate,
  ) => Stream.value(const []);
  @override
  Stream<List<HabitPausePeriod>> watchPausePeriodsFor(LocalDate date) =>
      Stream.value(const []);
  @override
  Stream<List<HabitEntry>> watchAllEntries() => Stream.value(const []);
  @override
  Stream<List<HabitEntry>> watchEntriesForHabit(String habitId) =>
      Stream.value(const []);
  @override
  Future<List<HabitEntry>> loadEntriesPage({
    required String habitId,
    required int offset,
    required int limit,
  }) async => const [];
  @override
  Stream<List<HabitPausePeriod>> watchAllPausePeriods() =>
      Stream.value(const []);
  @override
  Future<void> save(HabitAggregate aggregate) async {}
  @override
  Future<HabitEntry> completeBinary({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required DateTime completedAt,
  }) => throw UnimplementedError();
  @override
  Future<HabitEntry> recordNumeric({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required double value,
    required DateTime recordedAt,
  }) => throw UnimplementedError();
}

HabitAggregate _aggregate() {
  final now = DateTime.utc(2026, 8, 5);
  final habit = Habit(
    id: 'habit-1',
    name: 'Focus',
    type: HabitType.timed,
    iconCode: 'timer',
    colorValue: 1,
    difficulty: HabitDifficulty.easy,
    targetValue: 60,
    unit: 'seconds',
    startDate: LocalDate(2026, 8, 5),
    status: HabitStatus.active,
    createdAt: now,
    updatedAt: now,
  );
  return HabitAggregate(
    habit: habit,
    schedule: HabitSchedule.daily(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}
