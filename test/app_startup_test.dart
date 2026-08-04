import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitquest/app/app.dart';
import 'package:habitquest/app/application.dart';

void main() {
  testWidgets('starts with the HabitQuest application shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: HabitQuestApp()));
    await tester.pumpAndSettle();

    expect(find.text('HabitQuest'), findsOneWidget);
    expect(find.textContaining('pushed the button'), findsNothing);
  });

  testWidgets('initializes dependencies before showing product UI', (
    tester,
  ) async {
    final initializer = _RecordingInitializer();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appInitializerProvider.overrideWithValue(initializer)],
        child: const HabitQuestApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(initializer.wasCalled, isTrue);
    expect(find.text('HabitQuest'), findsOneWidget);
  });
}

final class _RecordingInitializer implements AppInitializer {
  bool wasCalled = false;

  @override
  Future<void> initialize() async {
    wasCalled = true;
  }
}
