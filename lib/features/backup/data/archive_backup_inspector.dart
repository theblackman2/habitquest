import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import '../domain/backup_schema.dart';
import '../domain/backup_service.dart';

final class ArchiveBackupInspector implements BackupInspector, BackupReader {
  const ArchiveBackupInspector({this.maximumBytes = 100 * 1024 * 1024});

  final int maximumBytes;

  @override
  BackupPreview inspect({required String fileName, required Uint8List bytes}) {
    return read(fileName: fileName, bytes: bytes).preview;
  }

  @override
  InspectedBackup read({required String fileName, required Uint8List bytes}) {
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
    if (manifest.formatVersion != BackupManifest.currentFormatVersion) {
      throw BackupInspectionException(
        BackupInspectionError.unsupportedVersion,
        '${manifest.formatVersion}',
      );
    }
    final data = BackupData.fromJson(_json(dataFile));
    if (!_mapsEqual(manifest.recordCounts, data.recordCounts)) {
      throw const BackupInspectionException(
        BackupInspectionError.malformed,
        'Record counts do not match',
      );
    }
    _validateAttachments(files, manifest);
    final preview = BackupPreview(
      fileName: fileName,
      formatVersion: manifest.formatVersion,
      appVersion: manifest.appVersion,
      exportedAtUtc: manifest.exportedAtUtc,
      recordCounts: Map.unmodifiable(manifest.recordCounts),
      checksumValid: manifest.dataSha256 == data.sha256Hex,
    );
    return InspectedBackup(preview: preview, data: data);
  }

  void _validateAttachments(
    Map<String, ArchiveFile> files,
    BackupManifest manifest,
  ) {
    final attachmentFiles = files.values.where(
      (file) => file.isFile && file.name.startsWith('attachments/'),
    );
    final attachmentNames = attachmentFiles.map((file) => file.name).toSet();
    if (!attachmentNames.containsAll(manifest.attachmentSha256.keys) ||
        !manifest.attachmentSha256.keys.toSet().containsAll(attachmentNames)) {
      throw const BackupInspectionException(
        BackupInspectionError.malformed,
        'Attachment manifest does not match',
      );
    }
    for (final file in attachmentFiles) {
      final checksum = sha256.convert(file.content).toString();
      if (manifest.attachmentSha256[file.name] != checksum) {
        throw const BackupInspectionException(
          BackupInspectionError.malformed,
          'Attachment checksum does not match',
        );
      }
    }
    final unknown = files.keys.where(
      (name) =>
          name != 'manifest.json' &&
          name != 'data.json' &&
          name != 'attachments/' &&
          !name.startsWith('attachments/'),
    );
    if (unknown.isNotEmpty) {
      throw const BackupInspectionException(
        BackupInspectionError.malformed,
        'Unknown archive entry',
      );
    }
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

bool _mapsEqual(Map<String, int> left, Map<String, int> right) {
  if (left.length != right.length) return false;
  return left.entries.every((entry) => right[entry.key] == entry.value);
}
