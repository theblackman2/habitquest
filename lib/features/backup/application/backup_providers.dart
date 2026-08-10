import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/app_clock.dart';
import '../data/archive_backup_inspector.dart';
import '../data/drift_backup_service.dart';
import '../data/drift_backup_import_service.dart';
import '../data/platform_backup_file_exporter.dart';
import '../domain/backup_service.dart';

final backupServiceProvider = Provider<BackupService>(
  (ref) => DriftBackupService(
    database: ref.watch(appDatabaseProvider),
    clock: ref.watch(appClockProvider),
    appVersion: '1.0.0+1',
  ),
);

final backupFileExporterProvider = Provider<BackupFileExporter>(
  (ref) => const PlatformBackupFileExporter(),
);

final backupFilePickerProvider = Provider<BackupFilePicker>(
  (ref) => const PlatformBackupFilePicker(),
);

final backupInspectorProvider = Provider<BackupInspector>(
  (ref) => const ArchiveBackupInspector(),
);

final backupImportServiceProvider = Provider<BackupImportService>(
  (ref) => DriftBackupImportService(
    database: ref.watch(appDatabaseProvider),
    reader: const ArchiveBackupInspector(),
  ),
);
