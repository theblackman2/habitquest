import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/app_clock.dart';
import '../../today/application/today_dashboard_service.dart';
import '../data/drift_widget_sync_job_repository.dart';
import '../data/method_channel_widget_snapshot_writer.dart';
import '../domain/widget_sync_service.dart';
import 'default_widget_sync_service.dart';
import 'widget_snapshot_factory.dart';

final widgetSyncJobRepositoryProvider = Provider<WidgetSyncJobRepository>(
  (ref) => DriftWidgetSyncJobRepository(ref.watch(appDatabaseProvider)),
);

final widgetSnapshotWriterProvider = Provider<WidgetSnapshotWriter>(
  (ref) => const MethodChannelWidgetSnapshotWriter(),
);

final widgetSyncServiceProvider = Provider<WidgetSyncService>(
  (ref) => DefaultWidgetSyncService(
    jobs: ref.watch(widgetSyncJobRepositoryProvider),
    writer: ref.watch(widgetSnapshotWriterProvider),
    clock: ref.watch(appClockProvider),
  ),
);

final pendingWidgetSyncCountProvider = StreamProvider<int>(
  (ref) => ref
      .watch(widgetSyncJobRepositoryProvider)
      .watchPendingCount(maxAttempts: 5),
);

final widgetOutboxProcessorProvider = FutureProvider<WidgetSyncResult?>((
  ref,
) async {
  final pending = ref.watch(pendingWidgetSyncCountProvider);
  if (!pending.hasValue || pending.requireValue == 0) return null;
  final dashboardState = ref.watch(todayDashboardProvider);
  if (!dashboardState.hasValue) return null;
  await Future<void>.delayed(const Duration(milliseconds: 50));
  final dashboard = ref.read(todayDashboardProvider);
  if (!dashboard.hasValue) return null;
  final snapshot = WidgetSnapshotFactory(
    ref.read(appClockProvider),
  ).build(dashboard.requireValue);
  return ref.read(widgetSyncServiceProvider).sync(snapshot);
});
