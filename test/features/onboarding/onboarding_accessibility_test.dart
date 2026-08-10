import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/onboarding/presentation/onboarding_first_habit_screen.dart';
import 'package:habitquest/features/onboarding/presentation/onboarding_intro_flow.dart';
import 'package:habitquest/features/settings/presentation/settings_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('primary onboarding actions expose labels and 48dp targets', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      _testApp(OnboardingIntroFlow(onFinished: () {}, onSkip: () {})),
    );

    expect(find.bySemanticsLabel('Step 1 of 3'), findsOneWidget);
    expect(find.bySemanticsLabel('Next'), findsOneWidget);
    expect(
      tester.getSize(find.widgetWithText(FilledButton, 'Next')).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.widgetWithText(TextButton, 'Skip')).height,
      greaterThanOrEqualTo(48),
    );
    semantics.dispose();
  });

  testWidgets(
    'French dark onboarding supports 200 percent text on a narrow phone',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: _testApp(
            OnboardingFirstHabitScreen(onCreateHabit: () {}, onExplore: () {}),
            locale: const Locale('fr'),
            brightness: Brightness.dark,
            textScale: 2,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Commencez votre première quête'), findsOneWidget);
      expect(
        Theme.of(
          tester.element(find.text('Commencez votre première quête')),
        ).brightness,
        Brightness.dark,
      );
      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, -800),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('Créer ma première habitude'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Settings remains scrollable with French large text in dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: _testApp(
            const SettingsScreen(),
            locale: const Locale('fr'),
            brightness: Brightness.dark,
            textScale: 2,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Paramètres'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('7 derniers jours'),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('7 derniers jours'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _testApp(
  Widget child, {
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) {
  return MaterialApp(
    locale: locale,
    theme: buildAppTheme(
      brightness: brightness,
      accent: HabitQuestAccent.violet,
      reducedMotion: false,
    ),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: child,
  );
}
