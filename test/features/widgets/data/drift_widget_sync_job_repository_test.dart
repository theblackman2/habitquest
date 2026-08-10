import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/features/widgets/data/drift_widget_sync_job_repository.dart';

void main() {
  late AppDatabase database;
  late DriftWidgetSyncJobRepository repository;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftWidgetSyncJobRepository(database);
    for (var index = 0; index < 3; index++) {
      await database
          .into(database.widgetSyncJobs)
          .insert(
            WidgetSyncJobsCompanion.insert(
              reason: 'test',
              attempts: Value(index == 2 ? 5 : index),
              createdAt: Value(DateTime.utc(2026, 8, 10, index)),
            ),
          );
    }
  });

  tearDown(() => database.close());

  test('loads only retryable jobs and increments failed attempts', () async {
    final pending = await repository.loadPending(limit: 10, maxAttempts: 5);
    expect(pending.map((job) => job.attempts), [0, 1]);

    await repository.markFailed(pending);

    final rows = await database.select(database.widgetSyncJobs).get();
    expect(rows.map((job) => job.attempts), [1, 2, 5]);
  });

  test('marks a coalesced batch completed at one UTC instant', () async {
    final pending = await repository.loadPending(limit: 1, maxAttempts: 5);
    final instant = DateTime.utc(2026, 8, 10, 10);

    await repository.markCompleted(pending, instant);

    final rows = await database.select(database.widgetSyncJobs).get();
    expect(rows.first.completedAt?.toUtc(), instant);
    expect(rows.skip(1).every((job) => job.completedAt == null), isTrue);
  });

  test('reactively reports retryable outbox work', () async {
    final counts = repository.watchPendingCount(maxAttempts: 5);

    expect(await counts.first, 2);
  });
}
