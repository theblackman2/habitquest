import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/widget_sync_service.dart' as domain;

final class DriftWidgetSyncJobRepository
    implements domain.WidgetSyncJobRepository {
  const DriftWidgetSyncJobRepository(this.database);

  final AppDatabase database;

  @override
  Stream<int> watchPendingCount({required int maxAttempts}) {
    final query = database.select(database.widgetSyncJobs)
      ..where(
        (job) =>
            job.completedAt.isNull() &
            job.attempts.isSmallerThanValue(maxAttempts),
      );
    return query.watch().map((jobs) => jobs.length).distinct();
  }

  @override
  Future<List<domain.WidgetSyncJobRecord>> loadPending({
    required int limit,
    required int maxAttempts,
  }) async {
    final query = database.select(database.widgetSyncJobs)
      ..where(
        (job) =>
            job.completedAt.isNull() &
            job.attempts.isSmallerThanValue(maxAttempts),
      )
      ..orderBy([(job) => OrderingTerm.asc(job.id)])
      ..limit(limit);
    final jobs = await query.get();
    return jobs
        .map(
          (job) => domain.WidgetSyncJobRecord(
            id: job.id,
            reason: job.reason,
            payload: job.payload,
            attempts: job.attempts,
            createdAt: job.createdAt.toUtc(),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> markCompleted(
    List<domain.WidgetSyncJobRecord> jobs,
    DateTime instant,
  ) async {
    if (jobs.isEmpty) return;
    final ids = jobs.map((job) => job.id).toList(growable: false);
    await (database.update(database.widgetSyncJobs)
          ..where((job) => job.id.isIn(ids)))
        .write(WidgetSyncJobsCompanion(completedAt: Value(instant.toUtc())));
  }

  @override
  Future<void> markFailed(List<domain.WidgetSyncJobRecord> jobs) async {
    await database.transaction(() async {
      for (final job in jobs) {
        await (database.update(database.widgetSyncJobs)
              ..where((row) => row.id.equals(job.id)))
            .write(WidgetSyncJobsCompanion(attempts: Value(job.attempts + 1)));
      }
    });
  }
}
