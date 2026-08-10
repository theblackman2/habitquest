import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/backup_service.dart';

final class PlatformBackupFileExporter implements BackupFileExporter {
  const PlatformBackupFileExporter();

  @override
  Future<String?> save(
    BackupArtifact artifact, {
    required String typeLabel,
  }) async {
    try {
      final location = await getSaveLocation(
        suggestedName: artifact.fileName,
        acceptedTypeGroups: [_typeGroup(typeLabel)],
      );
      if (location == null) return null;
      await XFile.fromData(
        artifact.bytes,
        mimeType: 'application/zip',
        name: artifact.fileName,
      ).saveTo(location.path);
      return location.path;
    } on UnimplementedError {
      // Some platforms (e.g. iOS simulator) don't implement a save dialog.
      // Fall back to writing the file into the app documents directory.
      final dir = await getApplicationDocumentsDirectory();
      final out = File('${dir.path}/${artifact.fileName}');
      await out.writeAsBytes(artifact.bytes);
      return out.path;
    }
  }

  XTypeGroup _typeGroup(String label) => XTypeGroup(
    label: label,
    extensions: const ['dayforge'],
    mimeTypes: const ['application/zip'],
    uniformTypeIdentifiers: const ['com.dayforge.backup'],
  );
}

final class PlatformBackupFilePicker implements BackupFilePicker {
  const PlatformBackupFilePicker();

  @override
  Future<BackupArtifact?> pick({required String typeLabel}) async {
    final file = await openFile(acceptedTypeGroups: [_typeGroup(typeLabel)]);
    if (file == null) return null;
    return BackupArtifact(fileName: file.name, bytes: await file.readAsBytes());
  }

  XTypeGroup _typeGroup(String label) => XTypeGroup(
    label: label,
    extensions: const ['dayforge'],
    mimeTypes: const ['application/zip'],
    uniformTypeIdentifiers: const ['com.dayforge.backup'],
  );
}
