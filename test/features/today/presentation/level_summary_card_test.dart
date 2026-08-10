import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/gamification/domain/level_progress.dart';
import 'package:habitquest/features/today/presentation/widgets/level_summary_card.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('shows level XP and animates with shared motion', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          brightness: Brightness.light,
          accent: HabitQuestAccent.violet,
          reducedMotion: false,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: LevelSummaryCard(
            progress: LevelProgress(
              totalExperience: 1240,
              level: 7,
              title: LevelTitle.champion,
              experienceInLevel: 240,
              experienceForNextLevel: 1500,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Level 7 — Champion'), findsOneWidget);
    expect(find.text('240 / 1,500 XP'), findsOneWidget);
    final animation = tester.widget<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>),
    );
    expect(animation.duration, const Duration(milliseconds: 300));
  });

  testWidgets('reduced motion makes XP progress immediate', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          brightness: Brightness.dark,
          accent: HabitQuestAccent.teal,
          reducedMotion: true,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: LevelSummaryCard(
            progress: LevelProgress(
              totalExperience: 50,
              level: 1,
              title: LevelTitle.beginner,
              experienceInLevel: 50,
              experienceForNextLevel: 100,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final animation = tester.widget<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>),
    );
    expect(animation.duration, Duration.zero);
  });
}
