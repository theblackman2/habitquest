import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dayforge/app/theme/app_theme.dart';
import 'package:dayforge/features/habits/domain/habit_models.dart';
import 'package:dayforge/features/history/domain/habit_history.dart';
import 'package:dayforge/features/history/application/habit_history_service.dart';
import 'package:dayforge/features/history/presentation/habit_history_section.dart';
import 'package:dayforge/features/gamification/domain/streak_service.dart';
import 'package:dayforge/l10n/app_localizations.dart';

void main() {
  testWidgets('renders accessible heatmap states and recent entries', (
    tester,
  ) async {
    final history = _history();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitEntryPageProvider.overrideWith((ref, key) async {
            return history.entries.skip(key.offset).take(key.limit).toList();
          }),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.dark,
            accent: DayforgeAccent.violet,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: HabitHistoryView(history: history),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Habit history'), findsOneWidget);
    expect(find.bySemanticsLabel('Completion rate: 75%'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Current streak: 3-day streak'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('habit-statistics-card')), findsOneWidget);
    expect(find.byKey(const Key('habit-history-card')), findsOneWidget);
    expect(find.text('Recent entries'), findsOneWidget);
    expect(find.textContaining('4 glasses'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Monday, August 10, 2026: Partially completed'),
      findsOneWidget,
    );
  });

  testWidgets('loads cached timeline pages twenty entries at a time', (
    tester,
  ) async {
    final entries = _entries(21);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitEntryPageProvider.overrideWith((ref, key) async {
            return entries.skip(key.offset).take(key.limit).toList();
          }),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: DayforgeAccent.teal,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: PaginatedHabitTimeline(habitId: 'water', unit: 'glasses'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNWidgets(20));
    final loadMore = find.byKey(const Key('habit-history-load-more'));
    await tester.ensureVisible(loadMore);
    await tester.tap(loadMore);
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(21));
    expect(loadMore, findsNothing);
  });

  testWidgets('uses a guided empty state and supports large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final history = _history();
    final emptyHistory = HabitHistory(
      aggregate: history.aggregate,
      firstWeekday: history.firstWeekday,
      days: history.days,
      entries: const [],
      statistics: history.statistics,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.dark,
            accent: DayforgeAccent.pink,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: HabitHistoryView(history: emptyHistory),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('habit-history-empty-state')), findsOneWidget);
    expect(
      find.text('Complete or skip today to start building your history.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

List<HabitEntry> _entries(int count) {
  return [
    for (var index = 0; index < count; index++)
      HabitEntry(
        id: 'entry-$index',
        habitId: 'water',
        logicalDate: LocalDate(2026, 8, 10).addDays(-index),
        status: HabitEntryStatus.completed,
        numericValue: 8,
        createdAt: DateTime.utc(2026, 8, 10).subtract(Duration(days: index)),
        updatedAt: DateTime.utc(2026, 8, 10).subtract(Duration(days: index)),
      ),
  ];
}

HabitHistory _history() {
  final instant = DateTime.utc(2026, 8, 10, 8);
  final entry = HabitEntry(
    id: 'entry-1',
    habitId: 'water',
    logicalDate: LocalDate(2026, 8, 10),
    status: HabitEntryStatus.partial,
    numericValue: 4,
    createdAt: instant,
    updatedAt: instant,
  );
  final aggregate = HabitAggregate(
    habit: Habit(
      id: 'water',
      name: 'Water',
      type: HabitType.numeric,
      iconCode: 'water',
      colorValue: 0xFF00B894,
      difficulty: HabitDifficulty.easy,
      targetValue: 8,
      unit: 'glasses',
      startDate: LocalDate(2026, 5, 1),
      status: HabitStatus.active,
      createdAt: instant,
      updatedAt: instant,
    ),
    schedule: HabitSchedule.daily(
      id: 'schedule-water',
      habitId: 'water',
      timezoneId: 'Africa/Kinshasa',
    ),
  );
  return HabitHistory(
    aggregate: aggregate,
    firstWeekday: DateTime.monday,
    entries: [entry],
    statistics: const HabitStatistics(
      totalCompletions: 12,
      completionPercentage: 75,
      currentStreak: HabitStreak(count: 3, unit: HabitStreakUnit.days),
    ),
    days: [
      for (var offset = 83; offset >= 0; offset--)
        HabitHeatmapDay(
          date: LocalDate(2026, 8, 10).addDays(-offset),
          state: offset == 0
              ? HabitHeatmapState.partial
              : HabitHeatmapState.unscheduled,
          entry: offset == 0 ? entry : null,
        ),
    ],
  );
}
