import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../domain/backup_schema.dart';
import '../domain/backup_service.dart';

final class ArchiveBackupInspector implements BackupInspector {
  const ArchiveBackupInspector({this.maximumBytes = 100 * 1024 * 1024});

  final int maximumBytes;

  @override
  BackupPreview inspect({required String fileName, required Uint8List bytes}) {
    if (!fileName.toLowerCase().endsWith('.habitquest')) {
      throw const FormatException('Unsupported backup extension');
    }
    if (bytes.isEmpty || bytes.length > maximumBytes) {
      throw const FormatException('Backup size is invalid');
    }
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final files = <String, ArchiveFile>{};
    for (final file in archive.files) {
      if (file.name.startsWith('/') || file.name.split('/').contains('..')) {
        throw const FormatException('Unsafe backup entry');
      }
      if (files.containsKey(file.name)) {
        throw const FormatException('Duplicate backup entry');
      }
      files[file.name] = file;
    }
    final manifestFile = files['manifest.json'];
    final dataFile = files['data.json'];
    if (manifestFile == null ||
        dataFile == null ||
        !manifestFile.isFile ||
        !dataFile.isFile) {
      throw const FormatException('Required backup entries are missing');
    }
    final manifest = BackupManifest.fromJson(_json(manifestFile));
    final data = BackupData.fromJson(_json(dataFile));
    return BackupPreview(
      fileName: fileName,
      formatVersion: manifest.formatVersion,
      appVersion: manifest.appVersion,
      exportedAtUtc: manifest.exportedAtUtc,
      recordCounts: Map.unmodifiable(manifest.recordCounts),
      checksumValid: manifest.dataSha256 == data.sha256Hex,
    );
  }

  Map<String, Object?> _json(ArchiveFile file) {
    final content = file.content;
    if (content.length > maximumBytes) {
      throw const FormatException('Backup document is invalid');
    }
    final decoded = jsonDecode(utf8.decode(content));
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Backup document is invalid');
    }
    return decoded;
  }
}
