import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum WeekStart { monday, sunday }

final class HabitPreferences {
  const HabitPreferences({this.weekStart = WeekStart.monday});

  final WeekStart weekStart;

  HabitPreferences copyWith({WeekStart? weekStart}) {
    return HabitPreferences(weekStart: weekStart ?? this.weekStart);
  }

  @override
  bool operator ==(Object other) {
    return other is HabitPreferences && other.weekStart == weekStart;
  }

  @override
  int get hashCode => weekStart.hashCode;
}

abstract interface class HabitPreferencesRepository {
  Future<HabitPreferences> load();

  Future<void> save(HabitPreferences preferences);
}

final class SharedPreferencesHabitPreferencesRepository
    implements HabitPreferencesRepository {
  static const _weekStartKey = 'week_start';

  @override
  Future<HabitPreferences> load() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_weekStartKey);
    return HabitPreferences(
      weekStart: WeekStart.values.firstWhere(
        (value) => value.name == stored,
        orElse: () => WeekStart.monday,
      ),
    );
  }

  @override
  Future<void> save(HabitPreferences preferences) async {
    final storage = await SharedPreferences.getInstance();
    await storage.setString(_weekStartKey, preferences.weekStart.name);
  }
}

final habitPreferencesRepositoryProvider = Provider<HabitPreferencesRepository>(
  (ref) => SharedPreferencesHabitPreferencesRepository(),
);

final habitPreferencesControllerProvider =
    AsyncNotifierProvider<HabitPreferencesController, HabitPreferences>(
      HabitPreferencesController.new,
    );

final class HabitPreferencesController extends AsyncNotifier<HabitPreferences> {
  @override
  Future<HabitPreferences> build() {
    return ref.watch(habitPreferencesRepositoryProvider).load();
  }

  Future<void> setWeekStart(WeekStart weekStart) async {
    final current = state.value ?? const HabitPreferences();
    final updated = current.copyWith(weekStart: weekStart);
    final previous = state;
    state = AsyncData(updated);
    try {
      await ref.read(habitPreferencesRepositoryProvider).save(updated);
    } catch (error, stackTrace) {
      state = previous;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
