import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/app_clock.dart';
import '../domain/backup_schema.dart';
import '../domain/backup_service.dart';

final class DriftBackupService implements BackupService {
  const DriftBackupService({
    required this.database,
    required this.clock,
    required this.appVersion,
  });

  static const tableNames = <String>[
    'categories',
    'habits',
    'habit_schedules',
    'schedule_weekdays',
    'schedule_dates',
    'habit_pause_periods',
    'habit_entries',
    'timer_sessions',
    'reminders',
    'experience_transactions',
    'achievements',
    'user_achievements',
    'challenges',
    'quest_instances',
    'application_settings',
    'widget_sync_jobs',
  ];

  final AppDatabase database;
  final AppClock clock;
  final String appVersion;

  @override
  Future<BackupArtifact> createExport() async {
    final tables = <String, List<Map<String, Object?>>>{};
    await database.runInTransaction(() async {
      for (final table in tableNames) {
        final rows = await database
            .customSelect('SELECT * FROM "$table"')
            .get();
        tables[table] = rows
            .map((row) => Map<String, Object?>.from(row.data))
            .toList(growable: false);
      }
    });
    final data = BackupData(tables: tables);
    final exportedAt = clock.nowUtc();
    final manifest = BackupManifest(
      formatVersion: BackupManifest.currentFormatVersion,
      appVersion: appVersion,
      exportedAtUtc: exportedAt,
      dataSha256: data.sha256Hex,
      recordCounts: data.recordCounts,
    );
    final archive = Archive()
      ..addFile(ArchiveFile.string('manifest.json', manifest.encode()))
      ..addFile(ArchiveFile.string('data.json', data.encode()))
      ..addFile(ArchiveFile('attachments/', 0, Uint8List(0)));
    final encoded = ZipEncoder().encode(archive);
    final stamp = exportedAt.toUtc().toIso8601String().split('T').first;
    return BackupArtifact(
      fileName: 'habitquest-$stamp.habitquest',
      bytes: Uint8List.fromList(encoded),
    );
  }
}

Map<String, Object?> decodeBackupJson(List<int> bytes) =>
    jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
