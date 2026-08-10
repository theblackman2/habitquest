import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../habits/domain/habit_models.dart';
import '../data/drift_quest_service.dart';
import '../domain/daily_quest.dart';

final questServiceProvider = Provider<QuestService>(
  (ref) => DriftQuestService(ref.watch(appDatabaseProvider)),
);

final dailyQuestProvider = StreamProvider.family<DailyQuest, LocalDate>(
  (ref, date) => ref.watch(questServiceProvider).watchDailyQuest(date),
);
