import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/habits/application/timer_service.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/habits/presentation/binary_habit_form_screen.dart';
import 'package:habitquest/features/habits/presentation/timed_habit_form_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('recovers a paused timer and resumes it', (tester) async {
    final service = _TimerService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          timerServiceProvider.overrideWithValue(service),
          currentLocalDateProvider.overrideWithValue(LocalDate(2026, 8, 5)),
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
  });
}

final class _TimerService implements TimerService {
  bool resumed = false;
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
      TimerSnapshot(session: session, elapsedSeconds: 75);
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
