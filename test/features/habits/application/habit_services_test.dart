import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/ids/id_generator.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:habitquest/features/habits/application/habit_services.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/settings/application/habit_preferences_controller.dart';

void main() {
  final instant = DateTime.utc(2026, 8, 5, 8);

  test('current logical date follows the injected clock', () {
    final fixedInstant = DateTime.utc(2020, 2, 20, 12);
    final container = ProviderContainer(
      overrides: [
        appClockProvider.overrideWithValue(FixedAppClock(fixedInstant)),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(currentLocalDateProvider),
      LocalDate.fromDateTime(fixedInstant.toLocal()),
    );
  });

  test('creates a binary habit and selected-day schedule together', () async {
    final repository = _MemoryHabitRepository();
    final service = DefaultHabitCommandService(
      repository: repository,
      clock: FixedAppClock(instant),
      ids: _SequenceIds(),
    );

    final result = await service.createBinary(
      BinaryHabitDraft(
        name: '  Read  ',
        difficulty: HabitDifficulty.medium,
        startDate: LocalDate(2026, 8, 5),
        timezoneId: 'Africa/Kinshasa',
        selectedWeekdays: {DateTime.monday, DateTime.wednesday},
      ),
    );

    expect(result.habit.name, 'Read');
    expect(result.habit.type, HabitType.binary);
    expect(result.schedule.type, HabitScheduleType.selectedDays);
    expect(repository.saved, same(result));
  });

  test('completion rejects an unscheduled day before writing', () async {
    final repository = _MemoryHabitRepository();
    final commands = DefaultHabitCommandService(
      repository: repository,
      clock: FixedAppClock(instant),
      ids: _SequenceIds(),
    );
    await commands.createBinary(
      BinaryHabitDraft(
        name: 'Read',
        difficulty: HabitDifficulty.easy,
        startDate: LocalDate(2026, 8, 1),
        timezoneId: 'Africa/Kinshasa',
        selectedWeekdays: {DateTime.monday},
      ),
    );
    final completion = DefaultCompletionService(
      repository: repository,
      scheduleEngine: const DefaultScheduleEngine(),
      clock: FixedAppClock(instant),
      ids: _SequenceIds(),
    );

    await expectLater(
      completion.completeBinary(
        habitId: repository.saved!.habit.id,
        logicalDate: LocalDate(2026, 8, 5),
      ),
      throwsStateError,
    );
    expect(repository.completedEntry, isNull);
  });

  test('editing preserves identity and replaces the schedule', () async {
    final repository = _MemoryHabitRepository();
    final service = DefaultHabitCommandService(
      repository: repository,
      clock: FixedAppClock(instant),
      ids: _SequenceIds(),
    );
    final original = await service.createBinary(
      BinaryHabitDraft(
        name: 'Read',
        description: 'Before bed',
        difficulty: HabitDifficulty.easy,
        startDate: LocalDate(2026, 8, 5),
        timezoneId: 'Africa/Kinshasa',
      ),
    );

    final updated = await service.updateBinary(
      existing: original,
      draft: BinaryHabitDraft(
        name: 'Read a chapter',
        difficulty: HabitDifficulty.hard,
        startDate: original.habit.startDate,
        timezoneId: 'Africa/Kinshasa',
        selectedWeekdays: {DateTime.friday},
      ),
    );

    expect(updated.habit.id, original.habit.id);
    expect(updated.schedule.id, original.schedule.id);
    expect(updated.habit.name, 'Read a chapter');
    expect(updated.habit.description, isNull);
    expect(updated.schedule.weekdays, {DateTime.friday});
  });

  test('creates numeric habits with a positive target and unit', () async {
    final repository = _MemoryHabitRepository();
    final service = DefaultHabitCommandService(
      repository: repository,
      clock: FixedAppClock(instant),
      ids: _SequenceIds(),
    );

    final result = await service.createNumeric(
      NumericHabitDraft(
        name: 'Drink water',
        difficulty: HabitDifficulty.easy,
        targetValue: 8,
        unit: 'glasses',
        startDate: LocalDate(2026, 8, 5),
        timezoneId: 'Africa/Kinshasa',
      ),
    );

    expect(result.habit.type, HabitType.numeric);
    expect(result.habit.targetValue, 8);
    expect(result.habit.unit, 'glasses');
  });

  test('creates timed habits with a duration target in seconds', () async {
    final repository = _MemoryHabitRepository();
    final service = DefaultHabitCommandService(
      repository: repository,
      clock: FixedAppClock(instant),
      ids: _SequenceIds(),
    );

    final result = await service.createTimed(
      TimedHabitDraft(
        name: 'Focus',
        difficulty: HabitDifficulty.medium,
        targetSeconds: 1500,
        startDate: LocalDate(2026, 8, 5),
        timezoneId: 'Africa/Kinshasa',
      ),
    );

    expect(result.habit.type, HabitType.timed);
    expect(result.habit.targetValue, 1500);
    expect(result.habit.unit, 'seconds');
  });

  test('creates and explicitly confirms an avoidance habit', () async {
    final repository = _MemoryHabitRepository();
    final commands = DefaultHabitCommandService(
      repository: repository,
      clock: FixedAppClock(instant),
      ids: _SequenceIds(),
    );
    final aggregate = await commands.createAvoidance(
      AvoidanceHabitDraft(
        name: 'No soda',
        difficulty: HabitDifficulty.medium,
        startDate: LocalDate(2026, 8, 5),
        timezoneId: 'Africa/Kinshasa',
      ),
    );
    final completion = DefaultCompletionService(
      repository: repository,
      scheduleEngine: const DefaultScheduleEngine(),
      clock: FixedAppClock(instant),
      ids: _SequenceIds(),
    );
    final entry = await completion.confirmAvoidanceSuccess(
      habitId: aggregate.habit.id,
      logicalDate: LocalDate(2026, 8, 5),
    );

    expect(aggregate.habit.type, HabitType.avoidance);
    expect(entry.status, HabitEntryStatus.completed);
  });

  test(
    'entry editing enforces seven-day history and supports notes and undo',
    () async {
      final repository = _MemoryHabitRepository()..saved = _binaryAggregate();
      final service = DefaultEntryEditingService(
        repository: repository,
        clock: FixedAppClock(instant),
        ids: _SequenceIds(),
        today: LocalDate(2026, 8, 10),
        window: HistoricalEditingWindow.lastSevenDays,
      );

      final skipped = await service.skip(
        habitId: 'habit-history',
        date: LocalDate(2026, 8, 4),
        note: 'Travel day',
      );
      expect(skipped.status, HabitEntryStatus.skipped);
      expect(skipped.note, 'Travel day');
      final noted = await service.setNote(
        habitId: 'habit-history',
        date: LocalDate(2026, 8, 4),
        note: 'Planned travel',
      );
      expect(noted.note, 'Planned travel');
      await service.undo(habitId: 'habit-history', date: LocalDate(2026, 8, 4));
      expect(repository.completedEntry, isNull);

      await expectLater(
        service.skip(habitId: 'habit-history', date: LocalDate(2026, 8, 3)),
        throwsStateError,
      );
    },
  );
}

HabitAggregate _binaryAggregate() {
  final now = DateTime.utc(2026, 8, 1);
  final habit = Habit(
    id: 'habit-history',
    name: 'Read',
    type: HabitType.binary,
    iconCode: 'book',
    colorValue: 1,
    difficulty: HabitDifficulty.easy,
    startDate: LocalDate(2026, 8, 1),
    status: HabitStatus.active,
    createdAt: now,
    updatedAt: now,
  );
  return HabitAggregate(
    habit: habit,
    schedule: HabitSchedule.daily(
      id: 'schedule-history',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}

final class _SequenceIds implements IdGenerator {
  int _next = 0;

  @override
  String next() => 'id-${++_next}';
}

final class _MemoryHabitRepository implements HabitRepository {
  HabitAggregate? saved;
  HabitEntry? completedEntry;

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
  ) async => completedEntry = null;

  @override
  Future<HabitEntry?> findEntry(String habitId, LocalDate logicalDate) async =>
      completedEntry;

  @override
  Future<void> saveEntry(HabitEntry entry) async => completedEntry = entry;

  @override
  Future<HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required DateTime confirmedAt,
  }) => completeBinary(
    habitId: habitId,
    entryId: entryId,
    logicalDate: logicalDate,
    completedAt: confirmedAt,
  );

  @override
  Future<HabitEntry> completeBinary({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required DateTime completedAt,
  }) async {
    completedEntry = HabitEntry(
      id: entryId,
      habitId: habitId,
      logicalDate: logicalDate,
      status: HabitEntryStatus.completed,
      completedAt: completedAt,
      createdAt: completedAt,
      updatedAt: completedAt,
    );
    return completedEntry!;
  }

  @override
  Future<HabitAggregate?> findById(String habitId) async {
    return saved?.habit.id == habitId ? saved : null;
  }

  @override
  Future<HabitEntry> recordNumeric({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required double value,
    required DateTime recordedAt,
  }) async {
    completedEntry = HabitEntry(
      id: entryId,
      habitId: habitId,
      logicalDate: logicalDate,
      status: HabitEntryStatus.partial,
      numericValue: value,
      createdAt: recordedAt,
      updatedAt: recordedAt,
    );
    return completedEntry!;
  }

  @override
  Future<void> save(HabitAggregate aggregate) async {
    saved = aggregate;
  }

  @override
  Stream<List<HabitAggregate>> watchActive() {
    return Stream.value(saved == null ? [] : [saved!]);
  }

  @override
  Stream<List<HabitAggregate>> watchAll() => watchActive();

  @override
  Stream<List<HabitEntry>> watchEntriesBetween(
    LocalDate startDate,
    LocalDate endDate,
  ) => Stream.value(completedEntry == null ? [] : [completedEntry!]);

  @override
  Stream<List<HabitPausePeriod>> watchPausePeriodsFor(LocalDate date) =>
      Stream.value(const []);

  @override
  Stream<List<HabitEntry>> watchAllEntries() =>
      Stream.value(completedEntry == null ? [] : [completedEntry!]);

  @override
  Stream<List<HabitEntry>> watchEntriesForHabit(String habitId) =>
      watchAllEntries();

  @override
  Future<List<HabitEntry>> loadEntriesPage({
    required String habitId,
    required int offset,
    required int limit,
  }) async => (await watchAllEntries().first).skip(offset).take(limit).toList();

  @override
  Stream<List<HabitPausePeriod>> watchAllPausePeriods() =>
      Stream.value(const []);
}
