import 'dart:typed_data';

import 'backup_schema.dart';

final class BackupArtifact {
  const BackupArtifact({required this.fileName, required this.bytes});

  final String fileName;
  final Uint8List bytes;
}

abstract interface class BackupService {
  Future<BackupArtifact> createExport();
}

abstract interface class BackupFileExporter {
  Future<String?> save(BackupArtifact artifact, {required String typeLabel});
}

final class BackupPreview {
  const BackupPreview({
    required this.fileName,
    required this.formatVersion,
    required this.appVersion,
    required this.exportedAtUtc,
    required this.recordCounts,
    required this.checksumValid,
  });

  final String fileName;
  final int formatVersion;
  final String appVersion;
  final DateTime exportedAtUtc;
  final Map<String, int> recordCounts;
  final bool checksumValid;

  int get totalRecords =>
      recordCounts.values.fold(0, (sum, value) => sum + value);
}

abstract interface class BackupInspector {
  BackupPreview inspect({required String fileName, required Uint8List bytes});
}

final class InspectedBackup {
  const InspectedBackup({required this.preview, required this.data});

  final BackupPreview preview;
  final BackupData data;
}

abstract interface class BackupReader {
  InspectedBackup read({required String fileName, required Uint8List bytes});
}

abstract interface class BackupImportService {
  Future<void> replace(BackupArtifact artifact);
}

abstract interface class BackupFilePicker {
  Future<BackupArtifact?> pick({required String typeLabel});
}

enum BackupInspectionError { malformed, unsupportedVersion }

final class BackupInspectionException implements Exception {
  const BackupInspectionException(this.error, [this.details]);

  final BackupInspectionError error;
  final String? details;

  @override
  String toString() => 'BackupInspectionException($error, $details)';
}
