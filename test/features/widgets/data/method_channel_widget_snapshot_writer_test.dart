import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/features/widgets/data/method_channel_widget_snapshot_writer.dart';
import 'package:habitquest/features/widgets/domain/widget_snapshot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'writes the versioned snapshot through the shared platform channel',
    () async {
      const channel = MethodChannel('test.habitquest/widgets');
      MethodCall? received;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            received = call;
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      final writer = MethodChannelWidgetSnapshotWriter(channel: channel);

      await writer.write(_snapshot());

      expect(received?.method, 'writeSnapshot');
      final arguments = received?.arguments as Map<Object?, Object?>;
      expect(arguments['schemaVersion'], WidgetSnapshotBundle.schemaVersion);
      expect(arguments['snapshot'], contains('"logicalDate":"2026-08-10"'));
    },
  );
}

WidgetSnapshotBundle _snapshot() => WidgetSnapshotBundle(
  generatedAtUtc: DateTime.utc(2026, 8, 10),
  daily: const DailyProgressWidgetSnapshot(
    logicalDate: '2026-08-10',
    completedHabits: 1,
    totalHabits: 1,
    percentage: 100,
  ),
  habits: const [],
);
