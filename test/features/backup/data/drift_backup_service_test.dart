import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/core/time/app_clock.dart';
import 'package:habitquest/features/backup/data/drift_backup_service.dart';
import 'package:habitquest/features/backup/domain/backup_schema.dart';

void main() {
  test('exports a complete checksummed habitquest ZIP', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database
        .into(database.categories)
        .insert(
          CategoriesCompanion.insert(
            id: 'health',
            nameKey: const Value('categoryHealth'),
            iconCode: 'heart',
            colorValue: 0xFF00AA00,
            isSystem: const Value(true),
            createdAt: Value(DateTime.utc(2026, 8, 1)),
          ),
        );
    final service = DriftBackupService(
      database: database,
      clock: FixedAppClock(DateTime.utc(2026, 8, 10, 12)),
      appVersion: '1.0.0+1',
    );

    final artifact = await service.createExport();
    final archive = ZipDecoder().decodeBytes(artifact.bytes);
    final files = {for (final file in archive.files) file.name: file};
    final data = BackupData.fromJson(
      jsonDecode(utf8.decode(files['data.json']!.content as List<int>))
          as Map<String, Object?>,
    );
    final manifest = BackupManifest.fromJson(
      jsonDecode(utf8.decode(files['manifest.json']!.content as List<int>))
          as Map<String, Object?>,
    );

    expect(artifact.fileName, 'habitquest-2026-08-10.habitquest');
    expect(files, contains('attachments/'));
    expect(data.tables['categories'], hasLength(1));
    expect(manifest.dataSha256, data.sha256Hex);
    expect(manifest.recordCounts['categories'], 1);
  });
}
