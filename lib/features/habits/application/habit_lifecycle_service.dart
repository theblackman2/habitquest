import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ids/id_generator.dart';
import '../../../core/time/app_clock.dart';
import '../domain/habit_models.dart';
import 'habit_services.dart';

abstract interface class HabitLifecycleService {
  Future<void> pause(String habitId, LocalDate date);

  Future<void> resume(String habitId, LocalDate date);

  Future<void> archive(String habitId);

  Future<void> restore(String habitId);

  Future<void> delete(String habitId);

  Future<void> undoDelete(String habitId);
}

final class DefaultHabitLifecycleService implements HabitLifecycleService {
  const DefaultHabitLifecycleService({
    required this.repository,
    required this.clock,
    required this.ids,
    this.undoWindow = const Duration(seconds: 10),
  });

  final HabitRepository repository;
  final AppClock clock;
  final IdGenerator ids;
  final Duration undoWindow;

  @override
  Future<void> pause(String habitId, LocalDate date) async {
    final aggregate = await _habit(habitId);
    if (aggregate.habit.status != HabitStatus.active) {
      throw StateError('Only active habits can be paused');
    }
    final now = clock.nowUtc();
    await repository.pauseHabit(
      HabitPausePeriod(
        id: ids.next(),
        habitId: habitId,
        startDate: date,
        createdAt: now,
      ),
      now,
    );
  }

  @override
  Future<void> resume(String habitId, LocalDate date) async {
    final aggregate = await _habit(habitId);
    if (aggregate.habit.status != HabitStatus.paused) {
      throw StateError('Habit is not paused');
    }
    await repository.resumeHabit(habitId, date, clock.nowUtc());
  }

  @override
  Future<void> archive(String habitId) =>
      repository.setHabitStatus(habitId, HabitStatus.archived, clock.nowUtc());

  @override
  Future<void> restore(String habitId) =>
      repository.setHabitStatus(habitId, HabitStatus.active, clock.nowUtc());

  @override
  Future<void> delete(String habitId) =>
      repository.setHabitStatus(habitId, HabitStatus.deleted, clock.nowUtc());

  @override
  Future<void> undoDelete(String habitId) async {
    final aggregate = await _habit(habitId);
    final deletedAt = aggregate.habit.deletedAt;
    if (aggregate.habit.status != HabitStatus.deleted || deletedAt == null) {
      throw StateError('Habit is not deleted');
    }
    if (clock.nowUtc().difference(deletedAt) > undoWindow) {
      throw StateError('Undo window has expired');
    }
    await restore(habitId);
  }

  Future<HabitAggregate> _habit(String habitId) async {
    final aggregate = await repository.findById(habitId);
    if (aggregate == null) throw StateError('Habit not found');
    return aggregate;
  }
}

final habitLifecycleServiceProvider = Provider<HabitLifecycleService>(
  (ref) => DefaultHabitLifecycleService(
    repository: ref.watch(habitRepositoryProvider),
    clock: ref.watch(appClockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);
