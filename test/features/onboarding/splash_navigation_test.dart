import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/router.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('splash presents the brand and enters onboarding', (
    tester,
  ) async {
    final router = createAppRouter(initialLocation: '/splash');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: buildAppTheme(
          brightness: Brightness.light,
          accent: HabitQuestAccent.violet,
          reducedMotion: false,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );

    expect(find.text('HabitQuest'), findsOneWidget);
    expect(find.text('Small steps, epic progress'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/onboarding');
    expect(find.text('Build habits that stick'), findsOneWidget);
  });
}
