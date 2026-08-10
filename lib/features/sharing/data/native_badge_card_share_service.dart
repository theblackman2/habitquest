import 'dart:typed_data';
import 'dart:ui';

import 'package:file_selector/file_selector.dart' hide XFile;
import 'package:share_plus/share_plus.dart';

import '../domain/badge_card_share_service.dart';

typedef SaveLocationPicker =
    Future<String?> Function(String fileName, String typeLabel);
typedef PngWriter = Future<void> Function(String path, Uint8List bytes);
typedef ShareInvoker = Future<ShareResult> Function(ShareParams params);

final class NativeBadgeCardShareService implements BadgeCardShareService {
  NativeBadgeCardShareService({
    SaveLocationPicker? pickSaveLocation,
    PngWriter? writePng,
    ShareInvoker? share,
  }) : _pickSaveLocation = pickSaveLocation ?? _defaultSaveLocation,
       _writePng = writePng ?? _defaultWrite,
       _share = share ?? SharePlus.instance.share;

  final SaveLocationPicker _pickSaveLocation;
  final PngWriter _writePng;
  final ShareInvoker _share;

  @override
  Future<String?> savePng({
    required Uint8List bytes,
    required String fileName,
    required String typeLabel,
  }) async {
    final path = await _pickSaveLocation(fileName, typeLabel);
    if (path == null) return null;
    await _writePng(path, bytes);
    return path;
  }

  @override
  Future<BadgeShareOutcome> sharePng({
    required Uint8List bytes,
    required String fileName,
    required String message,
    Rect? shareOrigin,
  }) async {
    final result = await _share(
      ShareParams(
        text: message,
        files: [XFile.fromData(bytes, mimeType: 'image/png')],
        fileNameOverrides: [fileName],
        sharePositionOrigin: shareOrigin,
      ),
    );
    return switch (result.status) {
      ShareResultStatus.success => BadgeShareOutcome.shared,
      ShareResultStatus.dismissed => BadgeShareOutcome.dismissed,
      ShareResultStatus.unavailable => BadgeShareOutcome.unavailable,
    };
  }

  static Future<String?> _defaultSaveLocation(
    String fileName,
    String typeLabel,
  ) async {
    final location = await getSaveLocation(
      suggestedName: fileName,
      acceptedTypeGroups: [
        XTypeGroup(
          label: typeLabel,
          extensions: ['png'],
          mimeTypes: ['image/png'],
          uniformTypeIdentifiers: ['public.png'],
        ),
      ],
    );
    return location?.path;
  }

  static Future<void> _defaultWrite(String path, Uint8List bytes) {
    return XFile.fromData(bytes, mimeType: 'image/png').saveTo(path);
  }
}
