import 'dart:typed_data';

final class BackupArtifact {
  const BackupArtifact({required this.fileName, required this.bytes});

  final String fileName;
  final Uint8List bytes;
}

abstract interface class BackupService {
  Future<BackupArtifact> createExport();
}

abstract interface class BackupFileExporter {
  Future<String?> save(BackupArtifact artifact);
}
