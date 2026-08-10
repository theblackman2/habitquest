import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/achievements/application/achievement_providers.dart';
import 'package:habitquest/features/achievements/domain/achievement.dart';
import 'package:habitquest/features/habits/application/habit_services.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/gamification/application/gamification_providers.dart';
import 'package:habitquest/features/gamification/domain/level_progress.dart';
import 'package:habitquest/features/gamification/domain/streak_service.dart';
import 'package:habitquest/features/quests/application/quest_providers.dart';
import 'package:habitquest/features/quests/domain/daily_quest.dart';
import 'package:habitquest/features/today/application/today_dashboard_service.dart';
import 'package:habitquest/features/today/application/completion_feedback_service.dart';
import 'package:habitquest/features/today/domain/today_dashboard.dart';
import 'package:habitquest/features/today/presentation/today_dashboard_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('shows the localized greeting, date, and empty action', (
    tester,
  ) async {
    var addPressed = false;
    await _pumpDashboard(
      tester,
      dashboard: TodayDashboard(
        date: LocalDate(2026, 8, 10),
        sections: {
          for (final section in TodaySection.values)
            section: <TodayHabitItem>[],
        },
      ),
      onAddHabit: () => addPressed = true,
    );

    expect(find.text('Good morning'), findsOneWidget);
    expect(find.textContaining('August 10, 2026'), findsOneWidget);
    expect(find.text('Your journey starts here'), findsOneWidget);
    await tester.tap(find.text('Create my first habit'));
    expect(addPressed, isTrue);
  });

  testWidgets('renders only non-empty dashboard sections', (tester) async {
    final aggregate = _aggregate();
    String? opened;
    await _pumpDashboard(
      tester,
      dashboard: TodayDashboard(
        date: LocalDate(2026, 8, 10),
        sections: {
          TodaySection.morning: [TodayHabitItem(aggregate: aggregate)],
          TodaySection.afternoon: const [],
          TodaySection.evening: const [],
          TodaySection.anytime: const [],
        },
      ),
      onOpenHabit: (id) => opened = id,
    );

    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Afternoon'), findsNothing);
    await tester.tap(find.text('Read'));
    expect(opened, 'habit-1');
  });

  testWidgets('completes a binary habit in one tap', (tester) async {
    final completion = _RecordingCompletionService();
    await _pumpDashboard(
      tester,
      dashboard: _dashboardWith(_aggregate()),
      completion: completion,
    );

    await tester.tap(find.byKey(const Key('habit-action-habit-1')));
    await tester.pumpAndSettle();

    expect(completion.binaryHabitId, 'habit-1');
    expect(completion.logicalDate, LocalDate(2026, 8, 10));
  });

  testWidgets('plays configured feedback and offers transactional undo', (
    tester,
  ) async {
    final completion = _RecordingCompletionService();
    final feedback = _RecordingFeedbackService();
    final editing = _RecordingEntryEditingService();
    await _pumpDashboard(
      tester,
      dashboard: _dashboardWith(_aggregate()),
      completion: completion,
      feedback: feedback,
      entryEditing: editing,
    );

    await tester.tap(find.byKey(const Key('habit-action-habit-1')));
    await tester.pumpAndSettle();
    expect(feedback.haptics, isTrue);
    expect(feedback.sound, isTrue);
    expect(find.text('Habit completed'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(editing.undoneHabitId, 'habit-1');
    expect(editing.undoneDate, LocalDate(2026, 8, 10));
    expect(find.text('Completion undone'), findsOneWidget);
  });

  testWidgets('records numeric progress through a two-step action', (
    tester,
  ) async {
    final completion = _RecordingCompletionService();
    await _pumpDashboard(
      tester,
      dashboard: _dashboardWith(
        _aggregate(
          type: HabitType.numeric,
          name: 'Water',
          targetValue: 8,
          unit: 'glasses',
        ),
      ),
      completion: completion,
    );

    expect(find.text('0 of 8 glasses'), findsOneWidget);
    await tester.tap(find.byKey(const Key('habit-action-habit-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Record progress'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('numeric-progress-value')),
      '4',
    );
    await tester.tap(find.text('Save progress'));
    await tester.pumpAndSettle();

    expect(completion.numericValue, 4);
    expect(completion.logicalDate, LocalDate(2026, 8, 10));
  });

  testWidgets('requires confirmation before recording avoidance success', (
    tester,
  ) async {
    final completion = _RecordingCompletionService();
    await _pumpDashboard(
      tester,
      dashboard: _dashboardWith(
        _aggregate(type: HabitType.avoidance, name: 'No soda'),
      ),
      completion: completion,
    );

    await tester.tap(find.byKey(const Key('habit-action-habit-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text("Confirm today's success?"), findsOneWidget);
    expect(completion.avoidanceHabitId, isNull);
    await tester.tap(find.text('Confirm success'));
    await tester.pumpAndSettle();

    expect(completion.avoidanceHabitId, 'habit-1');
  });

  testWidgets('opens a timed habit from its primary action', (tester) async {
    String? started;
    await _pumpDashboard(
      tester,
      dashboard: _dashboardWith(
        _aggregate(
          type: HabitType.timed,
          name: 'Focus',
          targetValue: 600,
          unit: 'seconds',
        ),
      ),
      onStartTimedHabit: (id) => started = id,
    );

    expect(find.text('00:00 of 10:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('habit-action-habit-1')));
    expect(started, 'habit-1');
  });

  testWidgets('formats card progress for the selected locale', (tester) async {
    final instant = DateTime.utc(2026, 8, 10, 9);
    await _pumpDashboard(
      tester,
      locale: const Locale('fr'),
      dashboard: _dashboardWith(
        _aggregate(
          type: HabitType.numeric,
          name: 'Eau',
          targetValue: 8,
          unit: 'verres',
        ),
        entry: HabitEntry(
          id: 'entry-1',
          habitId: 'habit-1',
          logicalDate: LocalDate(2026, 8, 10),
          status: HabitEntryStatus.partial,
          numericValue: 1.5,
          createdAt: instant,
          updatedAt: instant,
        ),
      ),
    );

    expect(find.text('1,5 sur 8 verres'), findsOneWidget);
  });

  testWidgets('presents proportional daily completion accessibly', (
    tester,
  ) async {
    final instant = DateTime.utc(2026, 8, 10, 9);
    await _pumpDashboard(
      tester,
      dashboard: _dashboardWith(
        _aggregate(
          type: HabitType.numeric,
          name: 'Water',
          targetValue: 8,
          unit: 'glasses',
        ),
        entry: HabitEntry(
          id: 'entry-1',
          habitId: 'habit-1',
          logicalDate: LocalDate(2026, 8, 10),
          status: HabitEntryStatus.partial,
          numericValue: 4,
          createdAt: instant,
          updatedAt: instant,
        ),
      ),
    );

    expect(find.text('50%'), findsOneWidget);
    expect(find.text('0 of 1 habits completed'), findsOneWidget);
    expect(find.text("You're almost there!"), findsNothing);
    expect(find.text('Good start — keep your quest moving.'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == '50% complete',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows habit and perfect-day streaks', (tester) async {
    await _pumpDashboard(
      tester,
      dashboard: _dashboardWith(
        _aggregate(),
        streak: const HabitStreak(count: 3, unit: HabitStreakUnit.days),
        perfectDayStreak: 2,
      ),
    );

    expect(find.text('3 day streak'), findsOneWidget);
    expect(find.text('Perfect-day streak'), findsOneWidget);
    expect(find.text('2 perfect days'), findsOneWidget);
    expect(find.text('Daily quest'), findsOneWidget);
    expect(find.text('+25 XP'), findsOneWidget);
  });

  testWidgets('queues an unseen badge celebration and marks it seen', (
    tester,
  ) async {
    final achievements = StreamController<List<AchievementProgress>>();
    final service = _RecordingAchievementService();
    addTearDown(achievements.close);
    await _pumpDashboard(
      tester,
      dashboard: _dashboardWith(_aggregate()),
      achievementStream: achievements.stream,
      achievementService: service,
    );

    achievements.add([_achievementProgress()]);
    await tester.pumpAndSettle();
    expect(find.text('Badge unlocked!'), findsOneWidget);
    expect(find.text('First Step'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(service.seenId, 'achievement.first_step');
  });
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required TodayDashboard dashboard,
  VoidCallback? onAddHabit,
  ValueChanged<String>? onOpenHabit,
  ValueChanged<String>? onStartTimedHabit,
  CompletionService? completion,
  Locale? locale,
  Stream<List<AchievementProgress>>? achievementStream,
  AchievementService? achievementService,
  CompletionFeedbackService? feedback,
  EntryEditingService? entryEditing,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentLocalDateTimeProvider.overrideWithValue(
          DateTime(2026, 8, 10, 9),
        ),
        todayDashboardProvider.overrideWithValue(AsyncData(dashboard)),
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
        dailyQuestProvider(LocalDate(2026, 8, 10)).overrideWith(
          (ref) => Stream.value(
            DailyQuest(
              id: 'quest-1',
              template: DailyQuestTemplate.completeTwo,
              logicalDate: LocalDate(2026, 8, 10),
              targetValue: 2,
              currentValue: 0,
              rewardExperience: 25,
              status: DailyQuestStatus.active,
            ),
          ),
        ),
        achievementProgressProvider.overrideWith(
          (ref) => achievementStream ?? Stream.value(const []),
        ),
        if (achievementService != null)
          achievementServiceProvider.overrideWithValue(achievementService),
        completionFeedbackServiceProvider.overrideWithValue(
          feedback ?? _RecordingFeedbackService(),
        ),
        if (entryEditing != null)
          entryEditingServiceProvider.overrideWithValue(entryEditing),
        if (completion != null)
          completionServiceProvider.overrideWithValue(completion),
      ],
      child: MaterialApp(
        locale: locale,
        theme: buildAppTheme(
          brightness: Brightness.light,
          accent: HabitQuestAccent.violet,
          reducedMotion: true,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TodayDashboardScreen(
          onAddHabit: onAddHabit ?? () {},
          onOpenHabit: onOpenHabit ?? (_) {},
          onStartTimedHabit: onStartTimedHabit ?? (_) {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

AchievementProgress _achievementProgress() => AchievementProgress(
  definition: const AchievementDefinition(
    id: 'achievement.first_step',
    category: 'completion',
    rarity: 'common',
    titleKey: 'achievementFirstStepTitle',
    descriptionKey: 'achievementFirstStepDescription',
    targetValue: 1,
    isHidden: false,
  ),
  currentValue: 1,
  unlockedAt: DateTime.utc(2026, 8, 10),
);

TodayDashboard _dashboardWith(
  HabitAggregate aggregate, {
  HabitEntry? entry,
  HabitStreak streak = const HabitStreak(count: 0, unit: HabitStreakUnit.days),
  int perfectDayStreak = 0,
}) {
  return TodayDashboard(
    date: LocalDate(2026, 8, 10),
    perfectDayStreak: perfectDayStreak,
    sections: {
      TodaySection.morning: [
        TodayHabitItem(aggregate: aggregate, entry: entry, streak: streak),
      ],
      TodaySection.afternoon: const [],
      TodaySection.evening: const [],
      TodaySection.anytime: const [],
    },
  );
}

HabitAggregate _aggregate({
  HabitType type = HabitType.binary,
  String name = 'Read',
  double? targetValue,
  String? unit,
}) {
  final instant = DateTime.utc(2026, 8, 1);
  final habit = Habit(
    id: 'habit-1',
    name: name,
    type: type,
    iconCode: 'book',
    colorValue: 0xFF6C5CE7,
    difficulty: HabitDifficulty.easy,
    targetValue: targetValue,
    unit: unit,
    startDate: LocalDate(2026, 8, 1),
    status: HabitStatus.active,
    createdAt: instant,
    updatedAt: instant,
  );
  return HabitAggregate(
    habit: habit,
    schedule: HabitSchedule.daily(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}

final class _RecordingCompletionService implements CompletionService {
  String? binaryHabitId;
  String? avoidanceHabitId;
  LocalDate? logicalDate;
  double? numericValue;

  @override
  Future<HabitEntry> completeBinary({
    required String habitId,
    required LocalDate logicalDate,
  }) async {
    binaryHabitId = habitId;
    this.logicalDate = logicalDate;
    return _entry(habitId, logicalDate);
  }

  @override
  Future<HabitEntry> confirmAvoidanceSuccess({
    required String habitId,
    required LocalDate logicalDate,
  }) async {
    avoidanceHabitId = habitId;
    this.logicalDate = logicalDate;
    return _entry(habitId, logicalDate);
  }

  @override
  Future<HabitEntry> recordNumeric({
    required String habitId,
    required LocalDate logicalDate,
    required double value,
  }) async {
    numericValue = value;
    this.logicalDate = logicalDate;
    return _entry(habitId, logicalDate, numericValue: value);
  }

  HabitEntry _entry(String habitId, LocalDate date, {double? numericValue}) {
    final instant = DateTime.utc(2026, 8, 10, 9);
    return HabitEntry(
      id: 'entry-1',
      habitId: habitId,
      logicalDate: date,
      status: HabitEntryStatus.completed,
      numericValue: numericValue,
      completedAt: instant,
      createdAt: instant,
      updatedAt: instant,
    );
  }
}

final class _RecordingAchievementService implements AchievementService {
  String? seenId;

  @override
  Future<void> markSeen(String achievementId) async => seenId = achievementId;

  @override
  Future<List<AchievementProgress>> recordProgress({
    required AchievementMetrics metrics,
    required DateTime recordedAt,
  }) async => const [];

  @override
  Stream<List<AchievementProgress>> watchProgress() => const Stream.empty();
}

final class _RecordingFeedbackService implements CompletionFeedbackService {
  bool? haptics;
  bool? sound;

  @override
  Future<void> play({required bool haptics, required bool sound}) async {
    this.haptics = haptics;
    this.sound = sound;
  }
}

final class _RecordingEntryEditingService implements EntryEditingService {
  String? undoneHabitId;
  LocalDate? undoneDate;

  @override
  Future<void> undo({required String habitId, required LocalDate date}) async {
    undoneHabitId = habitId;
    undoneDate = date;
  }

  @override
  Future<HabitEntry> correctBinary({
    required String habitId,
    required LocalDate date,
    required HabitEntryStatus status,
  }) => throw UnimplementedError();

  @override
  Future<HabitEntry> setNote({
    required String habitId,
    required LocalDate date,
    required String? note,
  }) => throw UnimplementedError();

  @override
  Future<HabitEntry> skip({
    required String habitId,
    required LocalDate date,
    String? note,
  }) => throw UnimplementedError();
}
