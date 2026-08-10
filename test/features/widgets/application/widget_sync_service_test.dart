import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:habitquest/features/widgets/application/default_widget_sync_service.dart';
import 'package:habitquest/features/widgets/domain/widget_snapshot.dart';
import 'package:habitquest/features/widgets/domain/widget_sync_service.dart';

void main() {
  test('coalesces pending jobs into one snapshot write', () async {
    final jobs = _Jobs([_job(1), _job(2)]);
    final writer = _Writer();
    final service = DefaultWidgetSyncService(
      jobs: jobs,
      writer: writer,
      clock: FixedAppClock(DateTime.utc(2026, 8, 10, 9)),
    );

    final result = await service.sync(_snapshot());

    expect(result.completedJobs, 2);
    expect(result.failedJobs, 0);
    expect(writer.writes, 1);
    expect(jobs.completed, [1, 2]);
  });

  test('increments attempts and leaves failed jobs retryable', () async {
    final jobs = _Jobs([_job(1, attempts: 2)]);
    final writer = _Writer(shouldFail: true);
    final service = DefaultWidgetSyncService(
      jobs: jobs,
      writer: writer,
      clock: FixedAppClock(DateTime.utc(2026, 8, 10, 9)),
    );

    final result = await service.sync(_snapshot());

    expect(result.failedJobs, 1);
    expect(jobs.failed.single.attempts, 2);
    expect(jobs.completed, isEmpty);
  });

  test('coalesces concurrent processors into one platform write', () async {
    final jobs = _Jobs([_job(1)]);
    final barrier = Completer<void>();
    final writer = _Writer(barrier: barrier);
    final service = DefaultWidgetSyncService(
      jobs: jobs,
      writer: writer,
      clock: FixedAppClock(DateTime.utc(2026, 8, 10, 9)),
    );

    final first = service.sync(_snapshot());
    final second = service.sync(_snapshot());
    await Future<void>.delayed(Duration.zero);
    expect(writer.writes, 1);
    barrier.complete();

    expect((await first).completedJobs, 1);
    expect((await second).completedJobs, 1);
    expect(writer.writes, 1);
  });
}

WidgetSyncJobRecord _job(int id, {int attempts = 0}) => WidgetSyncJobRecord(
  id: id,
  reason: 'habitCompletion',
  attempts: attempts,
  createdAt: DateTime.utc(2026, 8, 10),
);

WidgetSnapshotBundle _snapshot() => WidgetSnapshotBundle(
  generatedAtUtc: DateTime.utc(2026, 8, 10),
  daily: const DailyProgressWidgetSnapshot(
    logicalDate: '2026-08-10',
    completedHabits: 1,
    totalHabits: 2,
    percentage: 50,
  ),
  habits: const [],
);

final class _Jobs implements WidgetSyncJobRepository {
  _Jobs(this.pending);

  final List<WidgetSyncJobRecord> pending;
  final completed = <int>[];
  final failed = <WidgetSyncJobRecord>[];

  @override
  Stream<int> watchPendingCount({required int maxAttempts}) {
    return Stream.value(
      pending.where((job) => job.attempts < maxAttempts).length,
    );
  }

  @override
  Future<List<WidgetSyncJobRecord>> loadPending({
    required int limit,
    required int maxAttempts,
  }) async =>
      pending.where((job) => job.attempts < maxAttempts).take(limit).toList();

  @override
  Future<void> markCompleted(
    List<WidgetSyncJobRecord> jobs,
    DateTime instant,
  ) async {
    completed.addAll(jobs.map((job) => job.id));
  }

  @override
  Future<void> markFailed(List<WidgetSyncJobRecord> jobs) async {
    failed.addAll(jobs);
  }
}

final class _Writer implements WidgetSnapshotWriter {
  _Writer({this.shouldFail = false, this.barrier});

  final bool shouldFail;
  final Completer<void>? barrier;
  int writes = 0;

  @override
  Future<void> write(WidgetSnapshotBundle snapshot) async {
    writes += 1;
    await barrier?.future;
    if (shouldFail) throw StateError('Unavailable');
  }
}
