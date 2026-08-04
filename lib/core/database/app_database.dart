import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables.dart';

part 'app_database.g.dart';

abstract interface class LocalDatabase {
  int get schemaVersion;

  Future<void> verifyOpen();

  Future<T> runInTransaction<T>(Future<T> Function() action);
}

@DriftDatabase(
  tables: [
    Categories,
    Habits,
    HabitSchedules,
    ScheduleWeekdays,
    ScheduleDates,
    HabitPausePeriods,
    HabitEntries,
    TimerSessions,
    Reminders,
    ExperienceTransactions,
    Achievements,
    UserAchievements,
    Challenges,
    QuestInstances,
    ApplicationSettings,
    WidgetSyncJobs,
  ],
)
final class AppDatabase extends _$AppDatabase implements LocalDatabase {
  AppDatabase(super.executor);

  AppDatabase.defaults() : super(driftDatabase(name: 'habitquest'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  @override
  Future<void> verifyOpen() async {
    await customSelect('SELECT 1').getSingle();
  }

  @override
  Future<T> runInTransaction<T>(Future<T> Function() action) {
    return transaction(action);
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.defaults();
  ref.onDispose(database.close);
  return database;
});

final databaseInitializationProvider = FutureProvider<void>((ref) {
  return ref.read(appDatabaseProvider).verifyOpen();
});
