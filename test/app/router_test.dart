import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habitquest/app/router.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/habits/application/habit_services.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/gamification/application/gamification_providers.dart';
import 'package:habitquest/features/gamification/domain/level_progress.dart';
import 'package:habitquest/features/today/application/today_dashboard_service.dart';
import 'package:habitquest/features/today/domain/today_dashboard.dart';
import 'package:habitquest/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('navigates between primary shell destinations', (tester) async {
    final router = createAppRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(_testApplication(router));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);

    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/calendar');
    expect(find.text('Calendar'), findsWidgets);
  });

  testWidgets('resolves the typed habit deep-link contract', (tester) async {
    final router = createAppRouter(initialLocation: '/habit/habit-123');
    addTearDown(router.dispose);

    await tester.pumpWidget(_testApplication(router));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/habit/habit-123');
    expect(find.text('Habit not found.'), findsOneWidget);
  });

  testWidgets('resolves completion and quest deep-link contracts', (
    tester,
  ) async {
    final router = createAppRouter(initialLocation: '/complete/habit-123');
    addTearDown(router.dispose);

    await tester.pumpWidget(_testApplication(router));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/complete/habit-123');
    expect(find.text('Complete habit'), findsWidgets);

    router.go('/quest');
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/quest');
    expect(find.text('Quest'), findsWidgets);
  });

  testWidgets('renders a safe route error for unknown locations', (
    tester,
  ) async {
    final router = createAppRouter(initialLocation: '/not-a-route');
    addTearDown(router.dispose);

    await tester.pumpWidget(_testApplication(router));
    await tester.pumpAndSettle();

    expect(find.text('This destination is unavailable.'), findsOneWidget);
  });
}

Widget _testApplication(GoRouter router) {
  return ProviderScope(
    overrides: [
      habitRepositoryProvider.overrideWithValue(_EmptyHabitRepository()),
      completionServiceProvider.overrideWithValue(_CompletionService()),
      currentLocalDateTimeProvider.overrideWithValue(DateTime(2026, 8, 10, 9)),
      todayDashboardProvider.overrideWithValue(
        AsyncData(
          TodayDashboard(
            date: LocalDate(2026, 8, 10),
            sections: {
              for (final section in TodaySection.values)
                section: <TodayHabitItem>[],
            },
          ),
        ),
      ),
      levelProgressProvider.overrideWithValue(
        const AsyncData(
          LevelProgress(
            totalExperience: 0,
            level: 1,
            title: LevelTitle.beginner,
            experienceInLevel: 0,
            experienceForNextLevel: 100,
          ),
        ),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildAppTheme(
        brightness: Brightness.light,
        accent: HabitQuestAccent.violet,
        reducedMotion: true,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

final class _CompletionService implements CompletionService {
  @override
  Future<HabitEntry> completeBinary({
    required String habitId,
    required LocalDate logicalDate,
  }) async => HabitEntry(
    id: 'entry-$habitId',
    habitId: habitId,
    logicalDate: logicalDate,
    status: HabitEntryStatus.completed,
    completedAt: DateTime.utc(2026, 8, 10, 9),
    createdAt: DateTime.utc(2026, 8, 10, 9),
    updatedAt: DateTime.utc(2026, 8, 10, 9),
  );

  @override
  Future<HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required LocalDate logicalDate,
  }) => throw UnimplementedError();

  @override
  Future<HabitEntry> recordNumeric({
    required String habitId,
    required LocalDate logicalDate,
    required double value,
  }) => throw UnimplementedError();
}

final class _EmptyHabitRepository implements HabitRepository {
  @override
  Future<void> pauseHabit(HabitPausePeriod pause, DateTime updatedAt) =>
      throw UnimplementedError();
  @override
  Future<void> resumeHabit(
    String habitId,
    LocalDate resumeDate,
    DateTime updatedAt,
  ) => throw UnimplementedError();
  @override
  Future<void> setHabitStatus(
    String habitId,
    HabitStatus status,
    DateTime updatedAt,
  ) => throw UnimplementedError();
  @override
  Future<void> deleteEntry(
    String habitId,
    LocalDate logicalDate,
    DateTime changedAt,
  ) => throw UnimplementedError();
  @override
  Future<HabitEntry?> findEntry(String habitId, LocalDate logicalDate) async =>
      null;
  @override
  Future<void> saveEntry(HabitEntry entry) => throw UnimplementedError();
  @override
  Future<HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required DateTime confirmedAt,
  }) => throw UnimplementedError();

  @override
  Future<HabitEntry> completeBinary({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required DateTime completedAt,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<HabitEntry> recordNumeric({
    required String habitId,
    required String entryId,
    required LocalDate logicalDate,
    required double value,
    required DateTime recordedAt,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<HabitAggregate?> findById(String habitId) async => null;

  @override
  Future<void> save(HabitAggregate aggregate) {
    throw UnimplementedError();
  }

  @override
  Stream<List<HabitAggregate>> watchActive() => Stream.value(const []);

  @override
  Stream<List<HabitAggregate>> watchAll() => Stream.value(const []);

  @override
  Stream<List<HabitEntry>> watchEntriesBetween(
    LocalDate startDate,
    LocalDate endDate,
  ) => Stream.value(const []);

  @override
  Stream<List<HabitPausePeriod>> watchPausePeriodsFor(LocalDate date) =>
      Stream.value(const []);

  @override
  Stream<List<HabitEntry>> watchAllEntries() => Stream.value(const []);

  @override
  Stream<List<HabitEntry>> watchEntriesForHabit(String habitId) =>
      Stream.value(const []);

  @override
  Future<List<HabitEntry>> loadEntriesPage({
    required String habitId,
    required int offset,
    required int limit,
  }) async => const [];

  @override
  Stream<List<HabitPausePeriod>> watchAllPausePeriods() =>
      Stream.value(const []);
}
