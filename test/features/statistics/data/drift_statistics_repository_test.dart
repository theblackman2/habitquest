import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/features/statistics/data/drift_statistics_repository.dart';

void main() {
  late AppDatabase database;
  late DriftStatisticsRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftStatisticsRepository(database);
  });

  tearDown(() => database.close());

  test('aggregates overview metrics in SQLite and reacts to writes', () async {
    final values = StreamIterator(
      repository.watchOverview(periodStart: '2026-08-10'),
    );
    addTearDown(values.cancel);
    expect(await values.moveNext(), isTrue);
    expect(values.current.totalCompletions, 0);

    await database.transaction(() async {
      await database
          .into(database.habits)
          .insert(
            HabitsCompanion.insert(
              id: 'habit-1',
              name: 'Read',
              type: 'binary',
              iconCode: 'book',
              colorValue: 1,
              difficulty: 'easy',
              startDate: '2026-08-01',
              status: 'active',
            ),
          );
      await database
          .into(database.habitEntries)
          .insert(
            HabitEntriesCompanion.insert(
              id: 'entry-1',
              habitId: 'habit-1',
              scheduledDate: '2026-08-10',
              status: 'completed',
            ),
          );
      await database
          .into(database.habitEntries)
          .insert(
            HabitEntriesCompanion.insert(
              id: 'entry-2',
              habitId: 'habit-1',
              scheduledDate: '2026-08-03',
              status: 'failed',
            ),
          );
      await database
          .into(database.experienceTransactions)
          .insert(
            ExperienceTransactionsCompanion.insert(
              id: 'xp-1',
              sourceKey: 'xp-1',
              sourceType: 'habitCompletion',
              amount: 30,
              descriptionKey: 'xpHabitCompletion',
            ),
          );
    });

    expect(await values.moveNext(), isTrue);
    final value = values.current;
    expect(value.activeHabits, 1);
    expect(value.totalCompletions, 1);
    expect(value.periodCompletions, 1);
    expect(value.totalExperience, 30);
    expect(value.trackedDays, 2);

    final series = await repository
        .watchCompletionDays(startDate: '2026-08-01', endDate: '2026-08-10')
        .first;
    expect(series, hasLength(1));
    expect(series.single.date, '2026-08-10');
    expect(series.single.completions, 1);
  });
}
