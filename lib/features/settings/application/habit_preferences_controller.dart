import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum WeekStart { monday, sunday }

enum HistoricalEditingWindow { lastSevenDays, allHistory, disabled }

final class HabitPreferences {
  const HabitPreferences({
    this.weekStart = WeekStart.monday,
    this.dailyReminderEnabled = false,
    this.dailyReminderMinuteOfDay = 20 * 60,
    this.historicalEditingWindow = HistoricalEditingWindow.lastSevenDays,
  }) : assert(
         dailyReminderMinuteOfDay >= 0 && dailyReminderMinuteOfDay < 24 * 60,
       );

  final WeekStart weekStart;
  final bool dailyReminderEnabled;
  final int dailyReminderMinuteOfDay;
  final HistoricalEditingWindow historicalEditingWindow;

  HabitPreferences copyWith({
    WeekStart? weekStart,
    bool? dailyReminderEnabled,
    int? dailyReminderMinuteOfDay,
    HistoricalEditingWindow? historicalEditingWindow,
  }) {
    return HabitPreferences(
      weekStart: weekStart ?? this.weekStart,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderMinuteOfDay:
          dailyReminderMinuteOfDay ?? this.dailyReminderMinuteOfDay,
      historicalEditingWindow:
          historicalEditingWindow ?? this.historicalEditingWindow,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HabitPreferences &&
        other.weekStart == weekStart &&
        other.dailyReminderEnabled == dailyReminderEnabled &&
        other.dailyReminderMinuteOfDay == dailyReminderMinuteOfDay &&
        other.historicalEditingWindow == historicalEditingWindow;
  }

  @override
  int get hashCode => Object.hash(
    weekStart,
    dailyReminderEnabled,
    dailyReminderMinuteOfDay,
    historicalEditingWindow,
  );
}

abstract interface class HabitPreferencesRepository {
  Future<HabitPreferences> load();

  Future<void> save(HabitPreferences preferences);
}

final class SharedPreferencesHabitPreferencesRepository
    implements HabitPreferencesRepository {
  static const _weekStartKey = 'week_start';
  static const _dailyReminderEnabledKey = 'daily_reminder_enabled';
  static const _dailyReminderMinuteKey = 'daily_reminder_minute';
  static const _historicalEditingWindowKey = 'historical_editing_window';

  @override
  Future<HabitPreferences> load() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_weekStartKey);
    return HabitPreferences(
      weekStart: WeekStart.values.firstWhere(
        (value) => value.name == stored,
        orElse: () => WeekStart.monday,
      ),
      dailyReminderEnabled:
          preferences.getBool(_dailyReminderEnabledKey) ?? false,
      dailyReminderMinuteOfDay:
          preferences.getInt(_dailyReminderMinuteKey) ?? 20 * 60,
      historicalEditingWindow: HistoricalEditingWindow.values.firstWhere(
        (value) =>
            value.name == preferences.getString(_historicalEditingWindowKey),
        orElse: () => HistoricalEditingWindow.lastSevenDays,
      ),
    );
  }

  @override
  Future<void> save(HabitPreferences preferences) async {
    final storage = await SharedPreferences.getInstance();
    await Future.wait([
      storage.setString(_weekStartKey, preferences.weekStart.name),
      storage.setBool(
        _dailyReminderEnabledKey,
        preferences.dailyReminderEnabled,
      ),
      storage.setInt(
        _dailyReminderMinuteKey,
        preferences.dailyReminderMinuteOfDay,
      ),
      storage.setString(
        _historicalEditingWindowKey,
        preferences.historicalEditingWindow.name,
      ),
    ]);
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
    await _persist(current.copyWith(weekStart: weekStart));
  }

  Future<void> setDailyReminder({
    required bool enabled,
    int? minuteOfDay,
  }) async {
    final current = state.value ?? const HabitPreferences();
    await _persist(
      current.copyWith(
        dailyReminderEnabled: enabled,
        dailyReminderMinuteOfDay: minuteOfDay,
      ),
    );
  }

  Future<void> setHistoricalEditingWindow(
    HistoricalEditingWindow historicalEditingWindow,
  ) async {
    final current = state.value ?? const HabitPreferences();
    await _persist(
      current.copyWith(historicalEditingWindow: historicalEditingWindow),
    );
  }

  Future<void> _persist(HabitPreferences updated) async {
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
