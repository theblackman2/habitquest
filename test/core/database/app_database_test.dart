import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('creates schema version one with every core table', () async {
    await database.verifyOpen();
    final tables = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
        )
        .map((row) => row.read<String>('name'))
        .get();
    final userVersion = await database
        .customSelect('PRAGMA user_version')
        .map((row) => row.read<int>('user_version'))
        .getSingle();

    expect(database.schemaVersion, 1);
    expect(userVersion, 1);
    expect(
      tables,
      containsAll([
        'habits',
        'habit_schedules',
        'habit_entries',
        'experience_transactions',
        'achievements',
        'challenges',
        'quest_instances',
        'widget_sync_jobs',
      ]),
    );
  });

  test('enforces one entry per habit and logical date', () async {
    await _insertHabit(database);
    await database
        .into(database.habitEntries)
        .insert(
          HabitEntriesCompanion.insert(
            id: 'entry-1',
            habitId: 'habit-1',
            scheduledDate: '2026-08-04',
            status: 'completed',
          ),
        );

    expect(
      () => database
          .into(database.habitEntries)
          .insert(
            HabitEntriesCompanion.insert(
              id: 'entry-2',
              habitId: 'habit-1',
              scheduledDate: '2026-08-04',
              status: 'completed',
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test(
    'deleting a category retains its habits and clears the reference',
    () async {
      await database
          .into(database.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'category-1',
              customName: Value('Wellness'),
              iconCode: 'spa',
              colorValue: 0xFF00B894,
            ),
          );
      await _insertHabit(database, categoryId: 'category-1');

      await (database.delete(
        database.categories,
      )..where((row) => row.id.equals('category-1'))).go();

      final habit = await (database.select(
        database.habits,
      )..where((row) => row.id.equals('habit-1'))).getSingle();
      expect(habit.categoryId, isNull);
    },
  );

  test('rolls back every write when a transaction fails', () async {
    await _insertHabit(database);

    await expectLater(
      database.runInTransaction(() async {
        await database
            .into(database.habitEntries)
            .insert(
              HabitEntriesCompanion.insert(
                id: 'entry-1',
                habitId: 'habit-1',
                scheduledDate: '2026-08-04',
                status: 'completed',
              ),
            );
        throw StateError('force rollback');
      }),
      throwsStateError,
    );

    expect(await database.select(database.habitEntries).get(), isEmpty);
  });
}

Future<void> _insertHabit(AppDatabase database, {String? categoryId}) async {
  await database
      .into(database.habits)
      .insert(
        HabitsCompanion.insert(
          id: 'habit-1',
          name: 'Read',
          type: 'binary',
          categoryId: Value(categoryId),
          iconCode: 'book',
          colorValue: 0xFF6C5CE7,
          difficulty: 'easy',
          startDate: '2026-08-04',
          status: 'active',
        ),
      );
}
