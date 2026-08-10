import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/habits/application/timer_service.dart';
import 'package:habitquest/features/habits/application/habit_services.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/habits/presentation/timed_habit_form_screen.dart';
import 'package:habitquest/features/today/application/completion_feedback_service.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('recovers a paused timer and resumes it', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _TimerService();
    final feedback = _FeedbackService();
    final editing = _EntryEditingService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          timerServiceProvider.overrideWithValue(service),
          currentLocalDateProvider.overrideWithValue(LocalDate(2026, 8, 5)),
          completionFeedbackServiceProvider.overrideWithValue(feedback),
          entryEditingServiceProvider.overrideWithValue(editing),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: HabitQuestAccent.violet,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: TimedHabitTimerPanel(habit: _habit())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('00:01:15'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(service.resumed, isTrue);
    expect(find.text('Pause'), findsOneWidget);

    await tester.tap(find.text('Finish session'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(feedback.played, isTrue);
    expect(find.text('Habit completed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(editing.habitId, 'habit-1');
  });
}

final class _TimerService implements TimerService {
  bool resumed = false;
  bool finished = false;
  late HabitTimerSession session = HabitTimerSession(
    id: 'timer-1',
    habitId: 'habit-1',
    startedAt: DateTime.utc(2026, 8, 5, 8),
    pausedAt: DateTime.utc(2026, 8, 5, 8, 1, 15),
    accumulatedSeconds: 75,
    status: TimerSessionStatus.paused,
  );

  @override
  Future<TimerSnapshot?> recover(String habitId) async =>
      finished ? null : TimerSnapshot(session: session, elapsedSeconds: 75);
  @override
  Future<HabitTimerSession> resume(String habitId) async {
    resumed = true;
    session = HabitTimerSession(
      id: session.id,
      habitId: habitId,
      startedAt: DateTime.utc(2026, 8, 5, 9),
      accumulatedSeconds: 75,
      status: TimerSessionStatus.running,
    );
    return session;
  }

  @override
  Future<HabitTimerSession> pause(String habitId) => throw UnimplementedError();
  @override
  Future<HabitTimerSession> start({
    required String habitId,
    required LocalDate logicalDate,
  }) => throw UnimplementedError();
  @override
  Future<HabitEntry> finish({
    required String habitId,
    required LocalDate logicalDate,
  }) async {
    finished = true;
    final now = DateTime.utc(2026, 8, 5, 9, 2);
    return HabitEntry(
      id: 'entry-1',
      habitId: habitId,
      logicalDate: logicalDate,
      status: HabitEntryStatus.completed,
      durationSeconds: 75,
      completedAt: now,
      createdAt: now,
      updatedAt: now,
    );
  }
}

final class _FeedbackService implements CompletionFeedbackService {
  bool played = false;

  @override
  Future<void> play({required bool haptics, required bool sound}) async {
    played = haptics && sound;
  }
}

final class _EntryEditingService implements EntryEditingService {
  String? habitId;

  @override
  Future<void> undo({required String habitId, required LocalDate date}) async {
    this.habitId = habitId;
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

Habit _habit() {
  final now = DateTime.utc(2026, 8, 5);
  return Habit(
    id: 'habit-1',
    name: 'Focus',
    type: HabitType.timed,
    iconCode: 'timer',
    colorValue: 1,
    difficulty: HabitDifficulty.easy,
    targetValue: 300,
    unit: 'seconds',
    startDate: LocalDate(2026, 8, 5),
    status: HabitStatus.active,
    createdAt: now,
    updatedAt: now,
  );
}
