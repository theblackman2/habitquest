import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/backup/domain/backup_schema.dart';

void main() {
  test('serializes data canonically and calculates a stable checksum', () {
    const first = BackupData(
      tables: {
        'habits': [
          {'name': 'Read', 'id': 'habit-1'},
        ],
        'entries': [],
      },
    );
    const reordered = BackupData(
      tables: {
        'entries': [],
        'habits': [
          {'id': 'habit-1', 'name': 'Read'},
        ],
      },
    );

    expect(first.encode(), reordered.encode());
    expect(first.sha256Hex, reordered.sha256Hex);
    expect(first.sha256Hex, hasLength(64));
    expect(first.recordCounts, {'entries': 0, 'habits': 1});
  });

  test('round-trips a versioned manifest and data document', () {
    const data = BackupData(
      tables: {
        'habits': [
          {'id': 'habit-1'},
        ],
      },
    );
    final manifest = BackupManifest(
      formatVersion: BackupManifest.currentFormatVersion,
      appVersion: '1.0.0+1',
      exportedAtUtc: DateTime.utc(2026, 8, 10, 12),
      dataSha256: data.sha256Hex,
      recordCounts: data.recordCounts,
    );

    final decodedManifest = BackupManifest.fromJson(
      jsonDecode(manifest.encode()) as Map<String, Object?>,
    );
    final decodedData = BackupData.fromJson(
      jsonDecode(data.encode()) as Map<String, Object?>,
    );

    expect(decodedManifest.formatVersion, 1);
    expect(decodedManifest.dataSha256, data.sha256Hex);
    expect(decodedData.encode(), data.encode());
  });

  test('rejects malformed manifests and table rows', () {
    expect(
      () => BackupManifest.fromJson(const {}),
      throwsA(isA<FormatException>()),
    );
    expect(
      () => BackupData.fromJson(const {
        'tables': {
          'habits': ['not-a-row'],
        },
      }),
      throwsA(isA<FormatException>()),
    );
  });
}
