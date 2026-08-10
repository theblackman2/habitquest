import 'widget_snapshot.dart';

final class WidgetSyncJobRecord {
  const WidgetSyncJobRecord({
    required this.id,
    required this.reason,
    required this.attempts,
    required this.createdAt,
    this.payload,
  });

  final int id;
  final String reason;
  final String? payload;
  final int attempts;
  final DateTime createdAt;
}

abstract interface class WidgetSyncJobRepository {
  Stream<int> watchPendingCount({required int maxAttempts});

  Future<List<WidgetSyncJobRecord>> loadPending({
    required int limit,
    required int maxAttempts,
  });

  Future<void> markCompleted(List<WidgetSyncJobRecord> jobs, DateTime instant);

  Future<void> markFailed(List<WidgetSyncJobRecord> jobs);
}

abstract interface class WidgetSnapshotWriter {
  Future<void> write(WidgetSnapshotBundle snapshot);
}

final class WidgetSyncResult {
  const WidgetSyncResult({
    required this.completedJobs,
    required this.failedJobs,
  });

  final int completedJobs;
  final int failedJobs;

  bool get hadWork => completedJobs + failedJobs > 0;
}

abstract interface class WidgetSyncService {
  Future<WidgetSyncResult> sync(WidgetSnapshotBundle snapshot);
}
