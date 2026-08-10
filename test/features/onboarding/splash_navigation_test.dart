import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitquest/app/router.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/onboarding/application/onboarding_controller.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('splash presents the brand and enters onboarding', (
    tester,
  ) async {
    final router = createAppRouter(initialLocation: '/splash');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            _MemoryOnboardingRepository(),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: HabitQuestAccent.violet,
            reducedMotion: false,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );

    expect(find.text('HabitQuest'), findsOneWidget);
    expect(find.text('Small steps, epic progress'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));

    expect(router.state.uri.path, '/onboarding');
    expect(find.text('Build habits that stick'), findsOneWidget);
  });

  testWidgets('completed onboarding opens Today after splash', (tester) async {
    final router = createAppRouter(initialLocation: '/splash');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            _MemoryOnboardingRepository(completed: true),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: HabitQuestAccent.violet,
            reducedMotion: false,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));

    expect(router.state.uri.path, '/today');
    expect(find.text('Today'), findsWidgets);
  });
}

final class _MemoryOnboardingRepository implements OnboardingRepository {
  _MemoryOnboardingRepository({this.completed = false});

  bool completed;

  @override
  Future<bool> isCompleted() async => completed;

  @override
  Future<void> setCompleted(bool completed) async {
    this.completed = completed;
  }
}
