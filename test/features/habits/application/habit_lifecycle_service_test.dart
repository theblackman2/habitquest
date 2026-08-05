import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/core/ids/id_generator.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:habitquest/features/habits/application/habit_lifecycle_service.dart';
import 'package:habitquest/features/habits/data/drift_habit_repository.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart' as domain;

void main() {
  late AppDatabase database;
  late DriftHabitRepository repository;
  late _Clock clock;
  late DefaultHabitLifecycleService service;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftHabitRepository(database);
    clock = _Clock(DateTime.utc(2026, 8, 5, 8));
    service = DefaultHabitLifecycleService(
      repository: repository,
      clock: clock,
      ids: _Ids(),
    );
    await repository.save(_aggregate());
  });

  tearDown(() => database.close());

  test('pause and same-day resume leave no historical pause', () async {
    final date = domain.LocalDate(2026, 8, 5);
    await service.pause('habit-1', date);
    expect(
      (await repository.findById('habit-1'))?.habit.status,
      domain.HabitStatus.paused,
    );

    await service.resume('habit-1', date);
    expect(
      (await repository.findById('habit-1'))?.habit.status,
      domain.HabitStatus.active,
    );
    expect(await database.select(database.habitPausePeriods).get(), isEmpty);
  });

  test(
    'archive, restore, delete, and immediate undo preserve the habit',
    () async {
      await service.archive('habit-1');
      expect(
        (await repository.findById('habit-1'))?.habit.archivedAt,
        isNotNull,
      );
      await service.restore('habit-1');
      expect(
        (await repository.findById('habit-1'))?.habit.status,
        domain.HabitStatus.active,
      );

      await service.delete('habit-1');
      expect(
        (await repository.findById('habit-1'))?.habit.deletedAt,
        clock.instant,
      );
      clock.instant = clock.instant.add(const Duration(seconds: 9));
      await service.undoDelete('habit-1');
      expect(
        (await repository.findById('habit-1'))?.habit.status,
        domain.HabitStatus.active,
      );
    },
  );

  test('delete undo expires after ten seconds', () async {
    await service.delete('habit-1');
    clock.instant = clock.instant.add(const Duration(seconds: 11));
    await expectLater(service.undoDelete('habit-1'), throwsStateError);
  });
}

final class _Clock implements AppClock {
  _Clock(this.instant);
  DateTime instant;
  @override
  DateTime nowUtc() => instant;
}

final class _Ids implements IdGenerator {
  @override
  String next() => 'pause-1';
}

domain.HabitAggregate _aggregate() {
  final now = DateTime.utc(2026, 8, 5);
  final habit = domain.Habit(
    id: 'habit-1',
    name: 'Read',
    type: domain.HabitType.binary,
    iconCode: 'book',
    colorValue: 1,
    difficulty: domain.HabitDifficulty.easy,
    startDate: domain.LocalDate(2026, 8, 5),
    status: domain.HabitStatus.active,
    createdAt: now,
    updatedAt: now,
  );
  return domain.HabitAggregate(
    habit: habit,
    schedule: domain.HabitSchedule.daily(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}
