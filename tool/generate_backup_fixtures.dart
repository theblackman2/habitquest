import 'dart:io';

import 'package:archive/archive.dart';
import 'package:habitquest/features/backup/domain/backup_schema.dart';

const _tableNames = <String>[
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

void main() {
  final directory = Directory('test/fixtures/backups')
    ..createSync(recursive: true);
  final tables = {
    for (final table in _tableNames) table: <Map<String, Object?>>[],
  };
  tables['categories'] = [
    {
      'id': 'fixture-category',
      'name_key': 'categoryHealth',
      'icon_code': 'heart',
      'color_value': 4283215696,
      'is_system': 0,
      'created_at': 1785542400,
    },
  ];
  final data = BackupData(tables: tables);
  _write(
    directory,
    'valid-v1.habitquest',
    data,
    version: 1,
    checksum: data.sha256Hex,
  );
  _write(
    directory,
    'corrupt-checksum-v1.habitquest',
    data,
    version: 1,
    checksum: '0' * 64,
  );
  _write(
    directory,
    'future-v2.habitquest',
    data,
    version: 2,
    checksum: data.sha256Hex,
  );
}

void _write(
  Directory directory,
  String name,
  BackupData data, {
  required int version,
  required String checksum,
}) {
  final manifest = BackupManifest(
    formatVersion: version,
    appVersion: '1.0.0+fixture',
    exportedAtUtc: DateTime.utc(2026, 8, 10, 12),
    dataSha256: checksum,
    recordCounts: data.recordCounts,
  );
  final archive = Archive()
    ..addFile(ArchiveFile.string('manifest.json', manifest.encode()))
    ..addFile(ArchiveFile.string('data.json', data.encode()))
    ..addFile(ArchiveFile.directory('attachments/'));
  File(
    '${directory.path}/$name',
  ).writeAsBytesSync(ZipEncoder().encode(archive));
}
