import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/onboarding/presentation/onboarding_intro_flow.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('walks through the three localized introduction pages', (
    tester,
  ) async {
    var finished = false;

    await tester.pumpWidget(
      _testApp(
        OnboardingIntroFlow(onFinished: () => finished = true, onSkip: () {}),
      ),
    );

    expect(find.text('Build habits that stick'), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const Key('onboarding-step'))).label,
      contains('Step 1 of 3'),
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Level up your life'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Your progress belongs to you'), findsOneWidget);

    await tester.tap(find.text('Personalize my quest'));
    expect(finished, isTrue);
  });

  testWidgets('skip exits the introduction immediately', (tester) async {
    var skipped = false;
    await tester.pumpWidget(
      _testApp(
        OnboardingIntroFlow(onFinished: () {}, onSkip: () => skipped = true),
      ),
    );

    await tester.tap(find.text('Skip'));
    expect(skipped, isTrue);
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
