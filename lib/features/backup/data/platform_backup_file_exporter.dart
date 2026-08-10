import 'package:file_selector/file_selector.dart';

import '../domain/backup_service.dart';

final class PlatformBackupFileExporter implements BackupFileExporter {
  const PlatformBackupFileExporter();

  static const _typeGroup = XTypeGroup(
    label: 'HabitQuest backup',
    extensions: ['habitquest'],
    mimeTypes: ['application/zip'],
    uniformTypeIdentifiers: ['com.habitquest.backup'],
  );

  @override
  Future<String?> save(BackupArtifact artifact) async {
    final location = await getSaveLocation(
      suggestedName: artifact.fileName,
      acceptedTypeGroups: const [_typeGroup],
    );
    if (location == null) return null;
    await XFile.fromData(
      artifact.bytes,
      mimeType: 'application/zip',
      name: artifact.fileName,
    ).saveTo(location.path);
    return location.path;
  }
}

final class PlatformBackupFilePicker implements BackupFilePicker {
  const PlatformBackupFilePicker();

  static const _typeGroup = XTypeGroup(
    label: 'HabitQuest backup',
    extensions: ['habitquest'],
    mimeTypes: ['application/zip'],
    uniformTypeIdentifiers: ['com.habitquest.backup'],
  );

  @override
  Future<BackupArtifact?> pick() async {
    final file = await openFile(acceptedTypeGroups: const [_typeGroup]);
    if (file == null) return null;
    return BackupArtifact(fileName: file.name, bytes: await file.readAsBytes());
  }
}
