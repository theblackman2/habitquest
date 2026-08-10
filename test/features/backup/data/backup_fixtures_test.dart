import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/backup/data/archive_backup_inspector.dart';
import 'package:habitquest/features/backup/domain/backup_service.dart';

void main() {
  const inspector = ArchiveBackupInspector();

  test('versioned valid fixture passes inspection', () {
    final file = File('test/fixtures/backups/valid-v1.habitquest');
    final preview = inspector.inspect(
      fileName: file.uri.pathSegments.last,
      bytes: file.readAsBytesSync(),
    );

    expect(preview.formatVersion, 1);
    expect(preview.checksumValid, isTrue);
    expect(preview.recordCounts['categories'], 1);
  });

  test('versioned corrupt fixture exposes failed integrity', () {
    final file = File('test/fixtures/backups/corrupt-checksum-v1.habitquest');
    final preview = inspector.inspect(
      fileName: file.uri.pathSegments.last,
      bytes: file.readAsBytesSync(),
    );

    expect(preview.checksumValid, isFalse);
  });

  test('versioned future fixture is rejected explicitly', () {
    final file = File('test/fixtures/backups/future-v2.habitquest');

    expect(
      () => inspector.inspect(
        fileName: file.uri.pathSegments.last,
        bytes: file.readAsBytesSync(),
      ),
      throwsA(
        isA<BackupInspectionException>().having(
          (error) => error.error,
          'error',
          BackupInspectionError.unsupportedVersion,
        ),
      ),
    );
  });
}
