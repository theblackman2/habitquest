import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dayforge/core/database/app_database.dart';
import 'package:dayforge/core/time/app_clock.dart';
import 'package:dayforge/features/backup/data/archive_backup_inspector.dart';
import 'package:dayforge/features/backup/data/drift_backup_import_service.dart';
import 'package:dayforge/features/backup/data/drift_backup_service.dart';
import 'package:dayforge/features/backup/domain/backup_schema.dart';
import 'package:dayforge/features/backup/domain/backup_service.dart';

void main() {
  // Tests create multiple `AppDatabase` instances intentionally using
  // separate in-memory executors. Drift warns in debug builds when the
  // same generated database class is instantiated multiple times; this
  // is safe here because each instance uses its own executor. Silence
  // the warning to avoid noisy test output.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  test('transactionally replaces every owned table', () async {
    final source = AppDatabase(NativeDatabase.memory());
    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(source.close);
    addTearDown(target.close);
    await _insertCategory(source, 'source');
    await _insertCategory(target, 'old');
    final artifact = await DriftBackupService(
      database: source,
      clock: FixedAppClock(DateTime.utc(2026, 8, 10)),
      appVersion: '1.0.0+1',
    ).createExport();

    await DriftBackupImportService(
      database: target,
      reader: const ArchiveBackupInspector(),
    ).replace(artifact);

    final categories = await target.select(target.categories).get();
    expect(categories.map((row) => row.id), ['source']);
  });

  test('rolls back all deletions when one imported row fails', () async {
    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    await _insertCategory(target, 'preserved');
    final tables = {
      for (final table in DriftBackupService.tableNames)
        table: <Map<String, Object?>>[],
    };
    tables['categories'] = [
      {'id': 'invalid-missing-required-columns'},
    ];
    final artifact = _artifact(BackupData(tables: tables));

    await expectLater(
      DriftBackupImportService(
        database: target,
        reader: const ArchiveBackupInspector(),
      ).replace(artifact),
      throwsA(anything),
    );

    final categories = await target.select(target.categories).get();
    expect(categories.map((row) => row.id), ['preserved']);
  });
}

Future<void> _insertCategory(AppDatabase database, String id) {
  return database
      .into(database.categories)
      .insert(
        CategoriesCompanion.insert(
          id: id,
          nameKey: Value('category-$id'),
          iconCode: 'heart',
          colorValue: 1,
          isSystem: const Value(false),
          createdAt: Value(DateTime.utc(2026, 8, 1)),
        ),
      );
}

BackupArtifact _artifact(BackupData data) {
  final manifest = BackupManifest(
    formatVersion: 1,
    appVersion: '1.0.0+1',
    exportedAtUtc: DateTime.utc(2026, 8, 10),
    dataSha256: data.sha256Hex,
    recordCounts: data.recordCounts,
  );
  return BackupArtifact(
    fileName: 'restore.dayforge',
    bytes: Uint8List.fromList(
      ZipEncoder().encode(
        Archive()
          ..addFile(ArchiveFile.string('manifest.json', manifest.encode()))
          ..addFile(ArchiveFile.string('data.json', data.encode())),
      ),
    ),
  );
}
