import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart' show appDatabaseProvider;
import '../../../core/ids/id_generator.dart';
import '../../../core/time/app_clock.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../data/drift_habit_repository.dart';
import '../domain/habit_models.dart';

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => DriftHabitRepository(
    ref.read(appDatabaseProvider),
    weekStart:
        (ref.watch(habitPreferencesControllerProvider).value ??
                const HabitPreferences())
            .weekStart,
  ),
);

final activeHabitsProvider = StreamProvider<List<HabitAggregate>>(
  (ref) => ref.watch(habitRepositoryProvider).watchActive(),
);

final allHabitsProvider = StreamProvider<List<HabitAggregate>>(
  (ref) => ref.watch(habitRepositoryProvider).watchAll(),
);

final habitByIdProvider = FutureProvider.family<HabitAggregate?, String>(
  (ref, habitId) => ref.watch(habitRepositoryProvider).findById(habitId),
);

final currentLocalDateProvider = Provider<LocalDate>(
  (ref) =>
      LocalDate.fromDateTime(ref.watch(appClockProvider).nowUtc().toLocal()),
);

final habitEntryProvider =
    FutureProvider.family<HabitEntry?, ({String habitId, LocalDate date})>((
      ref,
      key,
    ) {
      return ref
          .watch(habitRepositoryProvider)
          .findEntry(key.habitId, key.date);
    });

final class BinaryHabitDraft {
  BinaryHabitDraft({
    required String name,
    required this.difficulty,
    required this.startDate,
    required this.timezoneId,
    this.description,
    this.selectedWeekdays = const {},
  }) : name = name.trim();

  final String name;
  final String? description;
  final HabitDifficulty difficulty;
  final LocalDate startDate;
  final String timezoneId;
  final Set<int> selectedWeekdays;

  bool get isDaily => selectedWeekdays.isEmpty;
}

final class NumericHabitDraft {
  NumericHabitDraft({
    required String name,
    required this.difficulty,
    required this.targetValue,
    required String unit,
    required this.startDate,
    required this.timezoneId,
    this.description,
    this.selectedWeekdays = const {},
  }) : name = name.trim(),
       unit = unit.trim() {
    if (!targetValue.isFinite || targetValue <= 0) {
      throw ArgumentError.value(targetValue, 'targetValue', 'Must be positive');
    }
    if (this.unit.isEmpty) {
      throw ArgumentError.value(unit, 'unit', 'Cannot be empty');
    }
  }

  final String name;
  final String? description;
  final HabitDifficulty difficulty;
  final double targetValue;
  final String unit;
  final LocalDate startDate;
  final String timezoneId;
  final Set<int> selectedWeekdays;

  bool get isDaily => selectedWeekdays.isEmpty;
}

final class TimedHabitDraft {
  TimedHabitDraft({
    required String name,
    required this.difficulty,
    required this.targetSeconds,
    required this.startDate,
    required this.timezoneId,
    this.description,
  }) : name = name.trim() {
    if (targetSeconds < 1) {
      throw ArgumentError.value(
        targetSeconds,
        'targetSeconds',
        'Must be positive',
      );
    }
  }

  final String name;
  final String? description;
  final HabitDifficulty difficulty;
  final int targetSeconds;
  final LocalDate startDate;
  final String timezoneId;
}

final class AvoidanceHabitDraft {
  AvoidanceHabitDraft({
    required String name,
    required this.difficulty,
    required this.startDate,
    required this.timezoneId,
    this.description,
  }) : name = name.trim();

  final String name;
  final String? description;
  final HabitDifficulty difficulty;
  final LocalDate startDate;
  final String timezoneId;
}

abstract interface class HabitCommandService {
  Future<HabitAggregate> createBinary(BinaryHabitDraft draft);

  Future<HabitAggregate> updateBinary({
    required HabitAggregate existing,
    required BinaryHabitDraft draft,
  });

  Future<HabitAggregate> createNumeric(NumericHabitDraft draft);

  Future<HabitAggregate> updateNumeric({
    required HabitAggregate existing,
    required NumericHabitDraft draft,
  });

  Future<HabitAggregate> createTimed(TimedHabitDraft draft);

  Future<HabitAggregate> updateTimed({
    required HabitAggregate existing,
    required TimedHabitDraft draft,
  });

  Future<HabitAggregate> createAvoidance(AvoidanceHabitDraft draft);

  Future<HabitAggregate> updateAvoidance({
    required HabitAggregate existing,
    required AvoidanceHabitDraft draft,
  });
}

final class DefaultHabitCommandService implements HabitCommandService {
  const DefaultHabitCommandService({
    required this.repository,
    required this.clock,
    required this.ids,
  });

  final HabitRepository repository;
  final AppClock clock;
  final IdGenerator ids;

  @override
  Future<HabitAggregate> createBinary(BinaryHabitDraft draft) async {
    final instant = clock.nowUtc();
    final habitId = ids.next();
    final aggregate = HabitAggregate(
      habit: Habit(
        id: habitId,
        name: draft.name,
        description: _optionalText(draft.description),
        type: HabitType.binary,
        iconCode: 'check_circle',
        colorValue: 0xFF6C5CE7,
        difficulty: draft.difficulty,
        startDate: draft.startDate,
        status: HabitStatus.active,
        createdAt: instant,
        updatedAt: instant,
      ),
      schedule: _schedule(id: ids.next(), habitId: habitId, draft: draft),
    );
    await repository.save(aggregate);
    return aggregate;
  }

  @override
  Future<HabitAggregate> createNumeric(NumericHabitDraft draft) async {
    final instant = clock.nowUtc();
    final habitId = ids.next();
    final aggregate = HabitAggregate(
      habit: Habit(
        id: habitId,
        name: draft.name,
        description: _optionalText(draft.description),
        type: HabitType.numeric,
        iconCode: 'numbers',
        colorValue: 0xFF0984E3,
        difficulty: draft.difficulty,
        targetValue: draft.targetValue,
        unit: draft.unit,
        startDate: draft.startDate,
        status: HabitStatus.active,
        createdAt: instant,
        updatedAt: instant,
      ),
      schedule: _numericSchedule(
        id: ids.next(),
        habitId: habitId,
        draft: draft,
      ),
    );
    await repository.save(aggregate);
    return aggregate;
  }

  @override
  Future<HabitAggregate> createTimed(TimedHabitDraft draft) async {
    final instant = clock.nowUtc();
    final habitId = ids.next();
    final aggregate = HabitAggregate(
      habit: Habit(
        id: habitId,
        name: draft.name,
        description: _optionalText(draft.description),
        type: HabitType.timed,
        iconCode: 'timer',
        colorValue: 0xFF00B894,
        difficulty: draft.difficulty,
        targetValue: draft.targetSeconds.toDouble(),
        unit: 'seconds',
        startDate: draft.startDate,
        status: HabitStatus.active,
        createdAt: instant,
        updatedAt: instant,
      ),
      schedule: HabitSchedule.daily(
        id: ids.next(),
        habitId: habitId,
        timezoneId: draft.timezoneId,
      ),
    );
    await repository.save(aggregate);
    return aggregate;
  }

  @override
  Future<HabitAggregate> createAvoidance(AvoidanceHabitDraft draft) async {
    final instant = clock.nowUtc();
    final habitId = ids.next();
    final aggregate = HabitAggregate(
      habit: Habit(
        id: habitId,
        name: draft.name,
        description: _optionalText(draft.description),
        type: HabitType.avoidance,
        iconCode: 'shield',
        colorValue: 0xFFF39C12,
        difficulty: draft.difficulty,
        startDate: draft.startDate,
        status: HabitStatus.active,
        createdAt: instant,
        updatedAt: instant,
      ),
      schedule: HabitSchedule.daily(
        id: ids.next(),
        habitId: habitId,
        timezoneId: draft.timezoneId,
      ),
    );
    await repository.save(aggregate);
    return aggregate;
  }

  @override
  Future<HabitAggregate> updateBinary({
    required HabitAggregate existing,
    required BinaryHabitDraft draft,
  }) async {
    if (existing.habit.type != HabitType.binary) {
      throw StateError('Only binary habits can be edited by this service');
    }
    final previous = existing.habit;
    final updated = HabitAggregate(
      habit: Habit(
        id: previous.id,
        name: draft.name,
        description: _optionalText(draft.description),
        type: previous.type,
        categoryId: previous.categoryId,
        iconCode: previous.iconCode,
        colorValue: previous.colorValue,
        difficulty: draft.difficulty,
        targetValue: previous.targetValue,
        unit: previous.unit,
        startDate: previous.startDate,
        endDate: previous.endDate,
        status: previous.status,
        shareName: previous.shareName,
        createdAt: previous.createdAt,
        updatedAt: clock.nowUtc(),
        archivedAt: previous.archivedAt,
        deletedAt: previous.deletedAt,
      ),
      schedule: _schedule(
        id: existing.schedule.id,
        habitId: existing.habit.id,
        draft: draft,
      ),
    );
    await repository.save(updated);
    return updated;
  }

  @override
  Future<HabitAggregate> updateNumeric({
    required HabitAggregate existing,
    required NumericHabitDraft draft,
  }) async {
    if (existing.habit.type != HabitType.numeric) {
      throw StateError('Habit is not numeric');
    }
    final previous = existing.habit;
    final updated = HabitAggregate(
      habit: Habit(
        id: previous.id,
        name: draft.name,
        description: _optionalText(draft.description),
        type: HabitType.numeric,
        categoryId: previous.categoryId,
        iconCode: previous.iconCode,
        colorValue: previous.colorValue,
        difficulty: draft.difficulty,
        targetValue: draft.targetValue,
        unit: draft.unit,
        startDate: previous.startDate,
        endDate: previous.endDate,
        status: previous.status,
        shareName: previous.shareName,
        createdAt: previous.createdAt,
        updatedAt: clock.nowUtc(),
        archivedAt: previous.archivedAt,
        deletedAt: previous.deletedAt,
      ),
      schedule: _numericSchedule(
        id: existing.schedule.id,
        habitId: previous.id,
        draft: draft,
      ),
    );
    await repository.save(updated);
    return updated;
  }

  @override
  Future<HabitAggregate> updateTimed({
    required HabitAggregate existing,
    required TimedHabitDraft draft,
  }) async {
    if (existing.habit.type != HabitType.timed) {
      throw StateError('Habit is not timed');
    }
    final old = existing.habit;
    final aggregate = HabitAggregate(
      habit: Habit(
        id: old.id,
        name: draft.name,
        description: _optionalText(draft.description),
        type: HabitType.timed,
        categoryId: old.categoryId,
        iconCode: old.iconCode,
        colorValue: old.colorValue,
        difficulty: draft.difficulty,
        targetValue: draft.targetSeconds.toDouble(),
        unit: 'seconds',
        startDate: old.startDate,
        endDate: old.endDate,
        status: old.status,
        shareName: old.shareName,
        createdAt: old.createdAt,
        updatedAt: clock.nowUtc(),
        archivedAt: old.archivedAt,
        deletedAt: old.deletedAt,
      ),
      schedule: existing.schedule,
    );
    await repository.save(aggregate);
    return aggregate;
  }

  @override
  Future<HabitAggregate> updateAvoidance({
    required HabitAggregate existing,
    required AvoidanceHabitDraft draft,
  }) async {
    if (existing.habit.type != HabitType.avoidance) {
      throw StateError('Habit is not avoidance');
    }
    final old = existing.habit;
    final aggregate = HabitAggregate(
      habit: Habit(
        id: old.id,
        name: draft.name,
        description: _optionalText(draft.description),
        type: old.type,
        categoryId: old.categoryId,
        iconCode: old.iconCode,
        colorValue: old.colorValue,
        difficulty: draft.difficulty,
        startDate: old.startDate,
        endDate: old.endDate,
        status: old.status,
        shareName: old.shareName,
        createdAt: old.createdAt,
        updatedAt: clock.nowUtc(),
        archivedAt: old.archivedAt,
        deletedAt: old.deletedAt,
      ),
      schedule: existing.schedule,
    );
    await repository.save(aggregate);
    return aggregate;
  }

  HabitSchedule _schedule({
    required String id,
    required String habitId,
    required BinaryHabitDraft draft,
  }) {
    if (draft.isDaily) {
      return HabitSchedule.daily(
        id: id,
        habitId: habitId,
        timezoneId: draft.timezoneId,
      );
    }
    return HabitSchedule.selectedDays(
      id: id,
      habitId: habitId,
      timezoneId: draft.timezoneId,
      weekdays: draft.selectedWeekdays,
    );
  }

  HabitSchedule _numericSchedule({
    required String id,
    required String habitId,
    required NumericHabitDraft draft,
  }) {
    if (draft.isDaily) {
      return HabitSchedule.daily(
        id: id,
        habitId: habitId,
        timezoneId: draft.timezoneId,
      );
    }
    return HabitSchedule.selectedDays(
      id: id,
      habitId: habitId,
      timezoneId: draft.timezoneId,
      weekdays: draft.selectedWeekdays,
    );
  }
}

abstract interface class CompletionService {
  Future<HabitEntry> completeBinary({
    required String habitId,
    required LocalDate logicalDate,
  });

  Future<HabitEntry> recordNumeric({
    required String habitId,
    required LocalDate logicalDate,
    required double value,
  });

  Future<HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required LocalDate logicalDate,
  });
}

final class DefaultCompletionService implements CompletionService {
  const DefaultCompletionService({
    required this.repository,
    required this.scheduleEngine,
    required this.clock,
    required this.ids,
  });

  final HabitRepository repository;
  final ScheduleEngine scheduleEngine;
  final AppClock clock;
  final IdGenerator ids;

  @override
  Future<HabitEntry> completeBinary({
    required String habitId,
    required LocalDate logicalDate,
  }) async {
    final aggregate = await repository.findById(habitId);
    if (aggregate == null) throw StateError('Habit not found');
    if (aggregate.habit.type != HabitType.binary) {
      throw StateError('Habit is not binary');
    }
    final evaluation = scheduleEngine.evaluate(
      habit: aggregate.habit,
      schedule: aggregate.schedule,
      date: logicalDate,
    );
    if (!evaluation.isDue) {
      throw StateError('Habit is not due on $logicalDate');
    }
    return repository.completeBinary(
      habitId: habitId,
      entryId: ids.next(),
      logicalDate: logicalDate,
      completedAt: clock.nowUtc(),
    );
  }

  @override
  Future<HabitEntry> recordNumeric({
    required String habitId,
    required LocalDate logicalDate,
    required double value,
  }) async {
    final aggregate = await repository.findById(habitId);
    if (aggregate == null) throw StateError('Habit not found');
    if (aggregate.habit.type != HabitType.numeric) {
      throw StateError('Habit is not numeric');
    }
    final evaluation = scheduleEngine.evaluate(
      habit: aggregate.habit,
      schedule: aggregate.schedule,
      date: logicalDate,
    );
    if (!evaluation.isDue) throw StateError('Habit is not due on $logicalDate');
    return repository.recordNumeric(
      habitId: habitId,
      entryId: ids.next(),
      logicalDate: logicalDate,
      value: value,
      recordedAt: clock.nowUtc(),
    );
  }

  @override
  Future<HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required LocalDate logicalDate,
  }) async {
    final aggregate = await repository.findById(habitId);
    if (aggregate == null) throw StateError('Habit not found');
    if (aggregate.habit.type != HabitType.avoidance) {
      throw StateError('Habit is not avoidance');
    }
    final evaluation = scheduleEngine.evaluate(
      habit: aggregate.habit,
      schedule: aggregate.schedule,
      date: logicalDate,
    );
    if (!evaluation.isDue) throw StateError('Habit is not due');
    return repository.confirmAvoidanceSuccess(
      habitId: habitId,
      entryId: ids.next(),
      logicalDate: logicalDate,
      confirmedAt: clock.nowUtc(),
    );
  }
}

final habitCommandServiceProvider = Provider<HabitCommandService>(
  (ref) => DefaultHabitCommandService(
    repository: ref.watch(habitRepositoryProvider),
    clock: ref.watch(appClockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final completionServiceProvider = Provider<CompletionService>(
  (ref) => DefaultCompletionService(
    repository: ref.watch(habitRepositoryProvider),
    scheduleEngine: const DefaultScheduleEngine(),
    clock: ref.watch(appClockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

abstract interface class EntryEditingService {
  Future<HabitEntry> skip({
    required String habitId,
    required LocalDate date,
    String? note,
  });

  Future<HabitEntry> setNote({
    required String habitId,
    required LocalDate date,
    required String? note,
  });

  Future<void> undo({required String habitId, required LocalDate date});

  Future<HabitEntry> correctBinary({
    required String habitId,
    required LocalDate date,
    required HabitEntryStatus status,
  });
}

final class DefaultEntryEditingService implements EntryEditingService {
  const DefaultEntryEditingService({
    required this.repository,
    required this.clock,
    required this.ids,
    required this.today,
    required this.window,
  });

  final HabitRepository repository;
  final AppClock clock;
  final IdGenerator ids;
  final LocalDate today;
  final HistoricalEditingWindow window;

  @override
  Future<HabitEntry> skip({
    required String habitId,
    required LocalDate date,
    String? note,
  }) => _write(habitId, date, HabitEntryStatus.skipped, note: note);

  @override
  Future<HabitEntry> setNote({
    required String habitId,
    required LocalDate date,
    required String? note,
  }) async {
    _ensureEditable(date);
    final existing = await repository.findEntry(habitId, date);
    if (existing == null) throw StateError('Entry not found');
    final now = clock.nowUtc();
    final updated = HabitEntry(
      id: existing.id,
      habitId: habitId,
      logicalDate: date,
      status: existing.status,
      numericValue: existing.numericValue,
      durationSeconds: existing.durationSeconds,
      note: _optionalText(note),
      completedAt: existing.completedAt,
      createdAt: existing.createdAt,
      updatedAt: now,
    );
    await repository.saveEntry(updated);
    return updated;
  }

  @override
  Future<void> undo({required String habitId, required LocalDate date}) async {
    _ensureEditable(date);
    await repository.deleteEntry(habitId, date, clock.nowUtc());
  }

  @override
  Future<HabitEntry> correctBinary({
    required String habitId,
    required LocalDate date,
    required HabitEntryStatus status,
  }) {
    if (status != HabitEntryStatus.completed &&
        status != HabitEntryStatus.skipped &&
        status != HabitEntryStatus.failed) {
      throw ArgumentError.value(status, 'status', 'Unsupported correction');
    }
    return _write(habitId, date, status);
  }

  Future<HabitEntry> _write(
    String habitId,
    LocalDate date,
    HabitEntryStatus status, {
    String? note,
  }) async {
    _ensureEditable(date);
    final aggregate = await repository.findById(habitId);
    if (aggregate == null) throw StateError('Habit not found');
    final existing = await repository.findEntry(habitId, date);
    final now = clock.nowUtc();
    final entry = HabitEntry(
      id: existing?.id ?? ids.next(),
      habitId: habitId,
      logicalDate: date,
      status: status,
      note: _optionalText(note) ?? existing?.note,
      completedAt: status == HabitEntryStatus.completed ? now : null,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await repository.saveEntry(entry);
    return entry;
  }

  void _ensureEditable(LocalDate date) {
    if (date.isAfter(today)) {
      throw StateError('Future entries cannot be edited');
    }
    final age = today.daysSince(date);
    final allowed = switch (window) {
      HistoricalEditingWindow.allHistory => true,
      HistoricalEditingWindow.lastSevenDays => age <= 6,
      HistoricalEditingWindow.disabled => age == 0,
    };
    if (!allowed) throw StateError('Entry is outside the editing window');
  }
}

final entryEditingServiceProvider = Provider<EntryEditingService>((ref) {
  final preferences =
      ref.watch(habitPreferencesControllerProvider).value ??
      const HabitPreferences();
  return DefaultEntryEditingService(
    repository: ref.watch(habitRepositoryProvider),
    clock: ref.watch(appClockProvider),
    ids: ref.watch(idGeneratorProvider),
    today: ref.watch(currentLocalDateProvider),
    window: preferences.historicalEditingWindow,
  );
});

String? _optionalText(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
