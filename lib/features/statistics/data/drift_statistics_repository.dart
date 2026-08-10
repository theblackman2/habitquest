import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/overview_statistics.dart';

final class DriftStatisticsRepository implements StatisticsRepository {
  const DriftStatisticsRepository(this.database);

  final AppDatabase database;

  @override
  Stream<OverviewStatistics> watchOverview({required String periodStart}) {
    return database
        .customSelect(
          '''
SELECT
  (SELECT COUNT(*) FROM habits WHERE status = 'active') AS active_habits,
  (SELECT COUNT(*) FROM habit_entries WHERE status = 'completed') AS total_completions,
  (SELECT COALESCE(SUM(amount), 0) FROM experience_transactions) AS total_experience,
  (SELECT COUNT(*) FROM habit_entries
    WHERE status = 'completed' AND scheduled_date >= ?) AS period_completions,
  (SELECT COUNT(DISTINCT scheduled_date) FROM habit_entries
    WHERE status != 'skipped') AS tracked_days
''',
          variables: [Variable.withString(periodStart)],
          readsFrom: {
            database.habits,
            database.habitEntries,
            database.experienceTransactions,
          },
        )
        .watchSingle()
        .map(
          (row) => OverviewStatistics(
            activeHabits: row.read<int>('active_habits'),
            totalCompletions: row.read<int>('total_completions'),
            totalExperience: row.read<int>('total_experience'),
            periodCompletions: row.read<int>('period_completions'),
            trackedDays: row.read<int>('tracked_days'),
          ),
        );
  }

  @override
  Stream<List<RecordedCompletionDay>> watchCompletionDays({
    required String startDate,
    required String endDate,
  }) {
    return database
        .customSelect(
          '''
SELECT scheduled_date, COUNT(*) AS completions
FROM habit_entries
WHERE status = 'completed' AND scheduled_date BETWEEN ? AND ?
GROUP BY scheduled_date
ORDER BY scheduled_date
''',
          variables: [
            Variable.withString(startDate),
            Variable.withString(endDate),
          ],
          readsFrom: {database.habitEntries},
        )
        .watch()
        .map(
          (rows) => rows
              .map(
                (row) => RecordedCompletionDay(
                  date: row.read<String>('scheduled_date'),
                  completions: row.read<int>('completions'),
                ),
              )
              .toList(growable: false),
        );
  }
}
