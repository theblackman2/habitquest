import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/features/habits/data/drift_habit_repository.dart';

void main() {
  test(
    'pages one habit efficiently with 500 habits and 100,000 entries',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await database.customStatement('''
WITH RECURSIVE ids(value) AS (
  SELECT 0 UNION ALL SELECT value + 1 FROM ids WHERE value < 499
)
INSERT INTO habits (
  id, name, type, icon_code, color_value, difficulty,
  start_date, status, share_name, created_at, updated_at
)
SELECT
  printf('habit-%d', value), printf('Habit %d', value), 'binary', 'check',
  1, 'easy', '2020-01-01', 'active', 0,
  CAST(strftime('%s', 'now') AS INTEGER) * 1000,
  CAST(strftime('%s', 'now') AS INTEGER) * 1000
FROM ids
''');
      await database.customStatement('''
WITH RECURSIVE
  habit_ids(value) AS (
    SELECT 0 UNION ALL SELECT value + 1 FROM habit_ids WHERE value < 499
  ),
  day_ids(value) AS (
    SELECT 0 UNION ALL SELECT value + 1 FROM day_ids WHERE value < 199
  )
INSERT INTO habit_entries (
  id, habit_id, scheduled_date, status, created_at, updated_at
)
SELECT
  printf('entry-%d-%d', habit_ids.value, day_ids.value),
  printf('habit-%d', habit_ids.value),
  date('2020-01-01', printf('+%d days', day_ids.value)),
  'completed',
  CAST(strftime('%s', 'now') AS INTEGER) * 1000,
  CAST(strftime('%s', 'now') AS INTEGER) * 1000
FROM habit_ids CROSS JOIN day_ids
''');
      final repository = DriftHabitRepository(database);
      final stopwatch = Stopwatch()..start();

      final entries = await repository.watchEntriesForHabit('habit-250').first;
      final page = await repository.loadEntriesPage(
        habitId: 'habit-250',
        offset: 20,
        limit: 20,
      );
      stopwatch.stop();

      expect(entries, hasLength(200));
      expect(page, hasLength(20));
      expect(page.first.logicalDate.toIso8601String(), '2020-06-28');
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 3)));
      final count = await database
          .customSelect('SELECT COUNT(*) AS value FROM habit_entries')
          .getSingle();
      expect(count.read<int>('value'), 100000);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}
