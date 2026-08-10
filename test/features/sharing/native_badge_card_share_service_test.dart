import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/sharing/data/native_badge_card_share_service.dart';
import 'package:habitquest/features/sharing/domain/badge_card_share_service.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  test('saves PNG only after the user chooses a destination', () async {
    var writes = 0;
    final service = NativeBadgeCardShareService(
      pickSaveLocation: (fileName, typeLabel) async {
        expect(fileName, 'badge.png');
        expect(typeLabel, 'PNG image');
        return '/chosen/card.png';
      },
      writePng: (path, bytes) async {
        writes++;
        expect(path, '/chosen/card.png');
        expect(bytes, [1, 2, 3]);
      },
    );

    final path = await service.savePng(
      bytes: Uint8List.fromList([1, 2, 3]),
      fileName: 'badge.png',
      typeLabel: 'PNG image',
    );

    expect(path, '/chosen/card.png');
    expect(writes, 1);
  });

  test('does not write when the save picker is dismissed', () async {
    var writes = 0;
    final service = NativeBadgeCardShareService(
      pickSaveLocation: (_, _) async => null,
      writePng: (_, _) async => writes++,
    );

    final path = await service.savePng(
      bytes: Uint8List.fromList([1, 2, 3]),
      fileName: 'badge.png',
      typeLabel: 'PNG image',
    );

    expect(path, isNull);
    expect(writes, 0);
  });

  test('passes in-memory PNG and stable filename to native share', () async {
    ShareParams? captured;
    final service = NativeBadgeCardShareService(
      share: (params) async {
        captured = params;
        return const ShareResult('activity', ShareResultStatus.success);
      },
    );

    final outcome = await service.sharePng(
      bytes: Uint8List.fromList([137, 80, 78, 71]),
      fileName: 'habitquest-badge.png',
      message: 'I unlocked a badge!',
    );

    expect(outcome, BadgeShareOutcome.shared);
    expect(captured?.fileNameOverrides, ['habitquest-badge.png']);
    expect(captured?.files, hasLength(1));
    expect(captured?.text, 'I unlocked a badge!');
  });
}
