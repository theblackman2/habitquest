import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/habits/presentation/numeric_habit_form_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('numeric entry sheet validates and submits partial progress', (
    tester,
  ) async {
    double? submitted;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          brightness: Brightness.light,
          accent: HabitQuestAccent.violet,
          reducedMotion: true,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: NumericEntrySheet(
            habit: _numericHabit(),
            onSubmit: (value) async => submitted = value,
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('numeric-progress-value')),
      '3.5',
    );
    await tester.tap(find.text('Save progress'));
    await tester.pumpAndSettle();

    expect(submitted, 3.5);
  });
}

Habit _numericHabit() {
  final now = DateTime.utc(2026, 8, 5);
  return Habit(
    id: 'habit-1',
    name: 'Water',
    type: HabitType.numeric,
    iconCode: 'numbers',
    colorValue: 1,
    difficulty: HabitDifficulty.easy,
    targetValue: 8,
    unit: 'glasses',
    startDate: LocalDate(2026, 8, 5),
    status: HabitStatus.active,
    createdAt: now,
    updatedAt: now,
  );
}
