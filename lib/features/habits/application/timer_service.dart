import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart' show appDatabaseProvider;
import '../../../core/ids/id_generator.dart';
import '../../../core/time/app_clock.dart';
import '../../settings/application/habit_preferences_controller.dart';
import '../data/drift_timer_session_repository.dart';
import '../domain/habit_models.dart';
import 'habit_services.dart';

final timerSessionRepositoryProvider = Provider<TimerSessionRepository>(
  (ref) => DriftTimerSessionRepository(
    ref.read(appDatabaseProvider),
    weekStart:
        (ref.watch(habitPreferencesControllerProvider).value ??
                const HabitPreferences())
            .weekStart,
  ),
);

final activeTimerProvider = StreamProvider.family<HabitTimerSession?, String>(
  (ref, habitId) =>
      ref.watch(timerSessionRepositoryProvider).watchActive(habitId),
);

final class TimerSnapshot {
  const TimerSnapshot({required this.session, required this.elapsedSeconds});

  final HabitTimerSession session;
  final int elapsedSeconds;
}

abstract interface class TimerService {
  Future<TimerSnapshot?> recover(String habitId);

  Future<HabitTimerSession> start({
    required String habitId,
    required LocalDate logicalDate,
  });

  Future<HabitTimerSession> pause(String habitId);

  Future<HabitTimerSession> resume(String habitId);

  Future<HabitEntry> finish({
    required String habitId,
    required LocalDate logicalDate,
  });
}

final class DefaultTimerService implements TimerService {
  const DefaultTimerService({
    required this.habits,
    required this.sessions,
    required this.scheduleEngine,
    required this.clock,
    required this.ids,
  });

  final HabitRepository habits;
  final TimerSessionRepository sessions;
  final ScheduleEngine scheduleEngine;
  final AppClock clock;
  final IdGenerator ids;

  @override
  Future<TimerSnapshot?> recover(String habitId) async {
    final session = await sessions.findActive(habitId);
    if (session == null) return null;
    return TimerSnapshot(
      session: session,
      elapsedSeconds: session.elapsedSecondsAt(clock.nowUtc()),
    );
  }

  @override
  Future<HabitTimerSession> start({
    required String habitId,
    required LocalDate logicalDate,
  }) async {
    final aggregate = await _timedHabit(habitId);
    final evaluation = scheduleEngine.evaluate(
      habit: aggregate.habit,
      schedule: aggregate.schedule,
      date: logicalDate,
    );
    if (!evaluation.isDue) throw StateError('Habit is not due');
    if (await sessions.findActive(habitId) != null) {
      throw StateError('Timer is already active');
    }
    final now = clock.nowUtc();
    final session = HabitTimerSession(
      id: ids.next(),
      habitId: habitId,
      startedAt: now,
      accumulatedSeconds: 0,
      status: TimerSessionStatus.running,
    );
    await sessions.save(session);
    return session;
  }

  @override
  Future<HabitTimerSession> pause(String habitId) async {
    final current = await _active(habitId);
    if (current.status != TimerSessionStatus.running) {
      throw StateError('Timer is not running');
    }
    final now = clock.nowUtc();
    final paused = HabitTimerSession(
      id: current.id,
      habitId: habitId,
      entryId: current.entryId,
      startedAt: current.startedAt,
      pausedAt: now,
      accumulatedSeconds: current.elapsedSecondsAt(now),
      status: TimerSessionStatus.paused,
    );
    await sessions.save(paused);
    return paused;
  }

  @override
  Future<HabitTimerSession> resume(String habitId) async {
    final current = await _active(habitId);
    if (current.status != TimerSessionStatus.paused) {
      throw StateError('Timer is not paused');
    }
    final resumed = HabitTimerSession(
      id: current.id,
      habitId: habitId,
      entryId: current.entryId,
      startedAt: clock.nowUtc(),
      accumulatedSeconds: current.accumulatedSeconds,
      status: TimerSessionStatus.running,
    );
    await sessions.save(resumed);
    return resumed;
  }

  @override
  Future<HabitEntry> finish({
    required String habitId,
    required LocalDate logicalDate,
  }) async {
    final aggregate = await _timedHabit(habitId);
    final current = await _active(habitId);
    final now = clock.nowUtc();
    final finalSession = HabitTimerSession(
      id: current.id,
      habitId: habitId,
      entryId: current.entryId,
      startedAt: current.startedAt,
      accumulatedSeconds: current.elapsedSecondsAt(now),
      status: TimerSessionStatus.completed,
    );
    return sessions.finish(
      session: finalSession,
      entryId: ids.next(),
      logicalDate: logicalDate,
      targetSeconds: aggregate.habit.targetValue!.round(),
      finishedAt: now,
    );
  }

  Future<HabitAggregate> _timedHabit(String habitId) async {
    final aggregate = await habits.findById(habitId);
    if (aggregate == null) throw StateError('Habit not found');
    if (aggregate.habit.type != HabitType.timed) {
      throw StateError('Habit is not timed');
    }
    return aggregate;
  }

  Future<HabitTimerSession> _active(String habitId) async {
    final session = await sessions.findActive(habitId);
    if (session == null) throw StateError('No active timer');
    return session;
  }
}

final timerServiceProvider = Provider<TimerService>(
  (ref) => DefaultTimerService(
    habits: ref.watch(habitRepositoryProvider),
    sessions: ref.watch(timerSessionRepositoryProvider),
    scheduleEngine: const DefaultScheduleEngine(),
    clock: ref.watch(appClockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);
