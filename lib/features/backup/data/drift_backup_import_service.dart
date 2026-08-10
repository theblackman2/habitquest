import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/backup_service.dart';
import 'drift_backup_service.dart';

final class DriftBackupImportService implements BackupImportService {
  const DriftBackupImportService({
    required this.database,
    required this.reader,
  });

  final AppDatabase database;
  final BackupReader reader;

  @override
  Future<void> replace(BackupArtifact artifact) async {
    final inspected = reader.read(
      fileName: artifact.fileName,
      bytes: artifact.bytes,
    );
    if (!inspected.preview.checksumValid) {
      throw const BackupInspectionException(
        BackupInspectionError.malformed,
        'Data checksum does not match',
      );
    }
    final expected = DriftBackupService.tableNames.toSet();
    if (inspected.data.tables.keys.toSet().difference(expected).isNotEmpty ||
        expected.difference(inspected.data.tables.keys.toSet()).isNotEmpty) {
      throw const BackupInspectionException(
        BackupInspectionError.malformed,
        'Database table set does not match',
      );
    }

    await database.runInTransaction(() async {
      for (final table in DriftBackupService.tableNames.reversed) {
        await database.customStatement('DELETE FROM "$table"');
      }
      for (final table in DriftBackupService.tableNames) {
        for (final row in inspected.data.tables[table]!) {
          await _insert(table, row);
        }
      }
    });
  }

  Future<void> _insert(String table, Map<String, Object?> row) async {
    if (row.isEmpty) {
      throw const BackupInspectionException(
        BackupInspectionError.malformed,
        'Empty database row',
      );
    }
    final columns = row.keys.map((column) => '"$column"').join(', ');
    final placeholders = List.filled(row.length, '?').join(', ');
    await database.customInsert(
      'INSERT INTO "$table" ($columns) VALUES ($placeholders)',
      variables: row.values.map(_variable).toList(growable: false),
    );
  }
}

Variable<Object> _variable(Object? value) => Variable<Object>(value);
