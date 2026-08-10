import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/backup/application/backup_providers.dart';
import 'package:habitquest/features/backup/domain/backup_service.dart';
import 'package:habitquest/features/backup/presentation/backup_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('shows a localized checksum preview before restore', (
    tester,
  ) async {
    final picker = _Picker();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backupFilePickerProvider.overrideWithValue(picker),
          backupInspectorProvider.overrideWithValue(_Inspector()),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: HabitQuestAccent.violet,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BackupScreen(),
        ),
      ),
    );

    await tester.tap(find.text('Inspect backup'));
    await tester.pumpAndSettle();

    expect(find.text('safe.habitquest'), findsOneWidget);
    expect(find.text('Checksum verified'), findsOneWidget);
    expect(find.text('3 records'), findsOneWidget);
    expect(picker.typeLabel, 'HabitQuest backup');
  });

  testWidgets('supports French dark mode and large text on a narrow phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final picker = _Picker();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backupFilePickerProvider.overrideWithValue(picker),
          backupInspectorProvider.overrideWithValue(_Inspector()),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          theme: buildAppTheme(
            brightness: Brightness.dark,
            accent: HabitQuestAccent.violet,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const BackupScreen(),
        ),
      ),
    );

    expect(find.text('Sauvegarde et restauration'), findsOneWidget);
    await tester.tap(find.text('Examiner une sauvegarde'));
    await tester.pumpAndSettle();
    expect(picker.typeLabel, 'Sauvegarde HabitQuest');
    await tester.scrollUntilVisible(
      find.text('Restaurer la sauvegarde'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Restaurer la sauvegarde'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

final class _Picker implements BackupFilePicker {
  String? typeLabel;

  @override
  Future<BackupArtifact?> pick({required String typeLabel}) async {
    this.typeLabel = typeLabel;
    return BackupArtifact(fileName: 'safe.habitquest', bytes: Uint8List(1));
  }
}

final class _Inspector implements BackupInspector {
  @override
  BackupPreview inspect({required String fileName, required Uint8List bytes}) {
    return BackupPreview(
      fileName: fileName,
      formatVersion: 1,
      appVersion: '1.0.0+1',
      exportedAtUtc: DateTime.utc(2026, 8, 10),
      recordCounts: const {'habits': 2, 'habit_entries': 1},
      checksumValid: true,
    );
  }
}
