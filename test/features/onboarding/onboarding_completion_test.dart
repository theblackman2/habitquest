import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/onboarding/application/onboarding_controller.dart';
import 'package:habitquest/features/onboarding/presentation/onboarding_first_habit_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('first-habit handoff persists completion before navigating', (
    tester,
  ) async {
    final repository = _MemoryOnboardingRepository();
    var createHabit = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [onboardingRepositoryProvider.overrideWithValue(repository)],
        child: _testApp(
          OnboardingFirstHabitScreen(
            onCreateHabit: () => createHabit = true,
            onExplore: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create my first habit'));
    await tester.pumpAndSettle();

    expect(repository.completed, isTrue);
    expect(createHabit, isTrue);
  });

  testWidgets('explore handoff also completes onboarding', (tester) async {
    final repository = _MemoryOnboardingRepository();
    var explored = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [onboardingRepositoryProvider.overrideWithValue(repository)],
        child: _testApp(
          OnboardingFirstHabitScreen(
            onCreateHabit: () {},
            onExplore: () => explored = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore first'));
    await tester.pumpAndSettle();

    expect(repository.completed, isTrue);
    expect(explored, isTrue);
  });
}

Widget _testApp(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(
      brightness: Brightness.light,
      accent: HabitQuestAccent.violet,
      reducedMotion: false,
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

final class _MemoryOnboardingRepository implements OnboardingRepository {
  bool completed = false;

  @override
  Future<bool> isCompleted() async => completed;

  @override
  Future<void> setCompleted(bool completed) async {
    this.completed = completed;
  }
}
