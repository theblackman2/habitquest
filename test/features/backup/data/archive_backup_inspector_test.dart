import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/backup/data/archive_backup_inspector.dart';
import 'package:habitquest/features/backup/domain/backup_schema.dart';
import 'package:habitquest/features/backup/domain/backup_service.dart';

void main() {
  test('previews counts and checksum without extracting', () {
    const data = BackupData(tables: {'habits': [], 'habit_entries': []});
    final manifest = BackupManifest(
      formatVersion: 1,
      appVersion: '1.0.0+1',
      exportedAtUtc: DateTime.utc(2026, 8, 10),
      dataSha256: data.sha256Hex,
      recordCounts: const {'habits': 0, 'habit_entries': 0},
    );
    final bytes = ZipEncoder().encode(
      Archive()
        ..addFile(ArchiveFile.string('manifest.json', manifest.encode()))
        ..addFile(ArchiveFile.string('data.json', data.encode())),
    );

    final preview = const ArchiveBackupInspector().inspect(
      fileName: 'safe.habitquest',
      bytes: Uint8List.fromList(bytes),
    );

    expect(preview.checksumValid, isTrue);
    expect(preview.totalRecords, 0);
    expect(preview.appVersion, '1.0.0+1');
  });

  test('rejects traversal, duplicates, and non-habitquest files', () {
    Uint8List zipWith(String name) => Uint8List.fromList(
      ZipEncoder().encode(Archive()..addFile(ArchiveFile.string(name, '{}'))),
    );
    const inspector = ArchiveBackupInspector();

    expect(
      () => inspector.inspect(fileName: 'bad.zip', bytes: zipWith('data.json')),
      throwsFormatException,
    );
    expect(
      () => inspector.inspect(
        fileName: 'bad.habitquest',
        bytes: zipWith('../manifest.json'),
      ),
      throwsFormatException,
    );
  });

  test('rejects future versions and inconsistent record counts', () {
    Uint8List backup({required int version, required int count}) {
      const data = BackupData(tables: {'habits': []});
      final manifest = BackupManifest(
        formatVersion: version,
        appVersion: '2.0.0',
        exportedAtUtc: DateTime.utc(2026, 8, 10),
        dataSha256: data.sha256Hex,
        recordCounts: {'habits': count},
      );
      return Uint8List.fromList(
        ZipEncoder().encode(
          Archive()
            ..addFile(ArchiveFile.string('manifest.json', manifest.encode()))
            ..addFile(ArchiveFile.string('data.json', data.encode())),
        ),
      );
    }

    const inspector = ArchiveBackupInspector();
    expect(
      () => inspector.inspect(
        fileName: 'future.habitquest',
        bytes: backup(version: 2, count: 0),
      ),
      throwsA(
        isA<BackupInspectionException>().having(
          (error) => error.error,
          'error',
          BackupInspectionError.unsupportedVersion,
        ),
      ),
    );
    expect(
      () => inspector.inspect(
        fileName: 'counts.habitquest',
        bytes: backup(version: 1, count: 1),
      ),
      throwsA(isA<BackupInspectionException>()),
    );
  });
}
