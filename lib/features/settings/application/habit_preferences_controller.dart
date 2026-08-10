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
    this.hapticsEnabled = true,
    this.soundEnabled = true,
  }) : assert(
         dailyReminderMinuteOfDay >= 0 && dailyReminderMinuteOfDay < 24 * 60,
       );

  final WeekStart weekStart;
  final bool dailyReminderEnabled;
  final int dailyReminderMinuteOfDay;
  final HistoricalEditingWindow historicalEditingWindow;
  final bool hapticsEnabled;
  final bool soundEnabled;

  HabitPreferences copyWith({
    WeekStart? weekStart,
    bool? dailyReminderEnabled,
    int? dailyReminderMinuteOfDay,
    HistoricalEditingWindow? historicalEditingWindow,
    bool? hapticsEnabled,
    bool? soundEnabled,
  }) {
    return HabitPreferences(
      weekStart: weekStart ?? this.weekStart,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderMinuteOfDay:
          dailyReminderMinuteOfDay ?? this.dailyReminderMinuteOfDay,
      historicalEditingWindow:
          historicalEditingWindow ?? this.historicalEditingWindow,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HabitPreferences &&
        other.weekStart == weekStart &&
        other.dailyReminderEnabled == dailyReminderEnabled &&
        other.dailyReminderMinuteOfDay == dailyReminderMinuteOfDay &&
        other.historicalEditingWindow == historicalEditingWindow &&
        other.hapticsEnabled == hapticsEnabled &&
        other.soundEnabled == soundEnabled;
  }

  @override
  int get hashCode => Object.hash(
    weekStart,
    dailyReminderEnabled,
    dailyReminderMinuteOfDay,
    historicalEditingWindow,
    hapticsEnabled,
    soundEnabled,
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
  static const _hapticsEnabledKey = 'haptics_enabled';
  static const _soundEnabledKey = 'sound_enabled';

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
      hapticsEnabled: preferences.getBool(_hapticsEnabledKey) ?? true,
      soundEnabled: preferences.getBool(_soundEnabledKey) ?? true,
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
      storage.setBool(_hapticsEnabledKey, preferences.hapticsEnabled),
      storage.setBool(_soundEnabledKey, preferences.soundEnabled),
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

  Future<void> setCompletionFeedback({
    bool? hapticsEnabled,
    bool? soundEnabled,
  }) async {
    final current = state.value ?? const HabitPreferences();
    await _persist(
      current.copyWith(
        hapticsEnabled: hapticsEnabled,
        soundEnabled: soundEnabled,
      ),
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
