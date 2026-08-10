import '../../../core/time/app_clock.dart';
import '../domain/widget_snapshot.dart';
import '../domain/widget_sync_service.dart';

final class DefaultWidgetSyncService implements WidgetSyncService {
  DefaultWidgetSyncService({
    required this.jobs,
    required this.writer,
    required this.clock,
    this.batchSize = 50,
    this.maxAttempts = 5,
  });

  final WidgetSyncJobRepository jobs;
  final WidgetSnapshotWriter writer;
  final AppClock clock;
  final int batchSize;
  final int maxAttempts;
  Future<WidgetSyncResult>? _inFlight;

  @override
  Future<WidgetSyncResult> sync(WidgetSnapshotBundle snapshot) {
    final active = _inFlight;
    if (active != null) return active;
    final operation = _sync(snapshot);
    _inFlight = operation;
    return operation.whenComplete(() => _inFlight = null);
  }

  Future<WidgetSyncResult> _sync(WidgetSnapshotBundle snapshot) async {
    final pending = await jobs.loadPending(
      limit: batchSize,
      maxAttempts: maxAttempts,
    );
    if (pending.isEmpty) {
      return const WidgetSyncResult(completedJobs: 0, failedJobs: 0);
    }
    try {
      await writer.write(snapshot);
      await jobs.markCompleted(pending, clock.nowUtc());
      return WidgetSyncResult(completedJobs: pending.length, failedJobs: 0);
    } on Object {
      await jobs.markFailed(pending);
      return WidgetSyncResult(completedJobs: 0, failedJobs: pending.length);
    }
  }
}
