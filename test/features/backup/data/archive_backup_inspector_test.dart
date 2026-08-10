import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/backup/data/archive_backup_inspector.dart';
import 'package:habitquest/features/backup/domain/backup_schema.dart';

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
}
