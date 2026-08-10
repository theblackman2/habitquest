import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/app_clock.dart';
import '../data/drift_widget_sync_job_repository.dart';
import '../data/method_channel_widget_snapshot_writer.dart';
import '../domain/widget_sync_service.dart';
import 'default_widget_sync_service.dart';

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
