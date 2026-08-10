import 'dart:typed_data';
import 'dart:ui';

enum BadgeShareOutcome { shared, dismissed, unavailable }

abstract interface class BadgeCardShareService {
  Future<String?> savePng({
    required Uint8List bytes,
    required String fileName,
    required String typeLabel,
  });

  Future<BadgeShareOutcome> sharePng({
    required Uint8List bytes,
    required String fileName,
    required String message,
    Rect? shareOrigin,
  });
}
