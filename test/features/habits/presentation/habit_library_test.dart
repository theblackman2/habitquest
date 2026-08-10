import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dayforge/app/theme/app_theme.dart';
import 'package:dayforge/features/habits/application/habit_services.dart';
import 'package:dayforge/features/habits/domain/habit_models.dart';
import 'package:dayforge/features/habits/presentation/habit_details_screen.dart';
import 'package:dayforge/features/habits/presentation/habit_library_screen.dart';
import 'package:dayforge/features/gamification/domain/streak_service.dart';
import 'package:dayforge/features/history/application/habit_history_service.dart';
import 'package:dayforge/features/history/domain/habit_history.dart';
import 'package:dayforge/l10n/app_localizations.dart';

void main() {
  testWidgets('searches and filters the habit library', (tester) async {
    String? opened;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allHabitsProvider.overrideWith(
            (ref) => Stream.value([
              _aggregate('read', 'Read', HabitType.binary),
              _aggregate('water', 'Drink water', HabitType.numeric),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: DayforgeAccent.violet,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HabitLibraryScreen(onOpenHabit: (id) => opened = id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    await tester.enterText(find.byType(SearchBar), 'water');
    await tester.pump();
    expect(find.text('Read'), findsNothing);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    expect(opened, 'water');
  });

  testWidgets('localizes habit details instead of exposing enum names', (
    tester,
  ) async {
    final aggregate = _aggregate('read', 'Lire', HabitType.binary);
    final today = LocalDate(2026, 8, 10);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentLocalDateProvider.overrideWithValue(today),
          habitByIdProvider('read').overrideWith((ref) async => aggregate),
          habitHistoryProvider(
            'read',
          ).overrideWith((ref) => AsyncData(_history(aggregate, today))),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: DayforgeAccent.violet,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HabitDetailsScreen(habitId: 'read', onEdit: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('habit-overview-card')), findsOneWidget);
    expect(find.byKey(const Key('habit-today-card')), findsOneWidget);
    expect(find.byKey(const Key('habit-primary-action')), findsOneWidget);
    expect(find.byKey(const Key('edit-habit-action')), findsOneWidget);
    expect(find.text('Oui ou non'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Tous les jours'), findsOneWidget);
    expect(find.text('Modifier l’habitude'), findsNothing);
    expect(find.textContaining('HabitScheduleType'), findsNothing);
  });
}

HabitHistory _history(HabitAggregate aggregate, LocalDate today) {
  return HabitHistory(
    aggregate: aggregate,
    firstWeekday: DateTime.monday,
    entries: const [],
    statistics: const HabitStatistics(
      totalCompletions: 0,
      completionPercentage: 0,
      currentStreak: HabitStreak(count: 0, unit: HabitStreakUnit.days),
    ),
    days: [
      for (var offset = 83; offset >= 0; offset--)
        HabitHeatmapDay(
          date: today.addDays(-offset),
          state: offset == 0
              ? HabitHeatmapState.missed
              : HabitHeatmapState.unscheduled,
        ),
    ],
  );
}

HabitAggregate _aggregate(String id, String name, HabitType type) {
  final now = DateTime.utc(2026, 8, 5);
  final habit = Habit(
    id: id,
    name: name,
    type: type,
    iconCode: 'flag',
    colorValue: 0xFF6C5CE7,
    difficulty: HabitDifficulty.easy,
    targetValue: type == HabitType.numeric ? 8 : null,
    unit: type == HabitType.numeric ? 'glasses' : null,
    startDate: LocalDate(2026, 8, 5),
    status: HabitStatus.active,
    createdAt: now,
    updatedAt: now,
  );
  return HabitAggregate(
    habit: habit,
    schedule: HabitSchedule.daily(
      id: 'schedule-$id',
      habitId: id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}
