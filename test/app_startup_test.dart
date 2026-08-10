import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitquest/app/app.dart';
import 'package:habitquest/app/application.dart';
import 'package:habitquest/core/database/reference_data_seeder.dart';
import 'package:habitquest/features/widgets/application/widget_sync_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('starts with the HabitQuest application shell', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          referenceDataInitializationProvider.overrideWith((ref) async {}),
          pendingWidgetSyncCountProvider.overrideWith((ref) => Stream.value(0)),
          appInitializerProvider.overrideWithValue(_RecordingInitializer()),
        ],
        child: const HabitQuestApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Build habits that stick'), findsOneWidget);
    expect(find.textContaining('pushed the button'), findsNothing);
  });

  testWidgets('initializes dependencies before showing product UI', (
    tester,
  ) async {
    final initializer = _RecordingInitializer();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          referenceDataInitializationProvider.overrideWith((ref) async {}),
          pendingWidgetSyncCountProvider.overrideWith((ref) => Stream.value(0)),
          appInitializerProvider.overrideWithValue(initializer),
        ],
        child: const HabitQuestApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(initializer.wasCalled, isTrue);
    expect(find.text('Build habits that stick'), findsOneWidget);
  });
}

final class _RecordingInitializer implements AppInitializer {
  bool wasCalled = false;

  @override
  Future<void> initialize() async {
    wasCalled = true;
  }
}
