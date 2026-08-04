import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';

final class AppThemeSettings {
  const AppThemeSettings({
    this.mode = ThemeMode.system,
    this.accent = HabitQuestAccent.violet,
    this.reducedMotion = false,
  });

  final ThemeMode mode;
  final HabitQuestAccent accent;
  final bool reducedMotion;

  AppThemeSettings copyWith({
    ThemeMode? mode,
    HabitQuestAccent? accent,
    bool? reducedMotion,
  }) {
    return AppThemeSettings(
      mode: mode ?? this.mode,
      accent: accent ?? this.accent,
      reducedMotion: reducedMotion ?? this.reducedMotion,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AppThemeSettings &&
        other.mode == mode &&
        other.accent == accent &&
        other.reducedMotion == reducedMotion;
  }

  @override
  int get hashCode => Object.hash(mode, accent, reducedMotion);
}

abstract interface class ThemeSettingsRepository {
  Future<AppThemeSettings> load();

  Future<void> save(AppThemeSettings settings);
}

final class SharedPreferencesThemeSettingsRepository
    implements ThemeSettingsRepository {
  static const _modeKey = 'theme_mode';
  static const _accentKey = 'theme_accent';
  static const _reducedMotionKey = 'reduced_motion';

  @override
  Future<AppThemeSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    return AppThemeSettings(
      mode: _enumByName(
        ThemeMode.values,
        preferences.getString(_modeKey),
        ThemeMode.system,
      ),
      accent: _enumByName(
        HabitQuestAccent.values,
        preferences.getString(_accentKey),
        HabitQuestAccent.violet,
      ),
      reducedMotion: preferences.getBool(_reducedMotionKey) ?? false,
    );
  }

  @override
  Future<void> save(AppThemeSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await Future.wait([
      preferences.setString(_modeKey, settings.mode.name),
      preferences.setString(_accentKey, settings.accent.name),
      preferences.setBool(_reducedMotionKey, settings.reducedMotion),
    ]);
  }
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final value in values) {
    if (value.name == name) {
      return value;
    }
  }
  return fallback;
}

final themeSettingsRepositoryProvider = Provider<ThemeSettingsRepository>(
  (ref) => SharedPreferencesThemeSettingsRepository(),
);

final themeControllerProvider =
    AsyncNotifierProvider<ThemeController, AppThemeSettings>(
      ThemeController.new,
    );

final class ThemeController extends AsyncNotifier<AppThemeSettings> {
  @override
  Future<AppThemeSettings> build() {
    return ref.watch(themeSettingsRepositoryProvider).load();
  }

  Future<void> setSettings(AppThemeSettings settings) async {
    final previous = state;
    state = AsyncData(settings);
    try {
      await ref.read(themeSettingsRepositoryProvider).save(settings);
    } catch (error, stackTrace) {
      state = previous;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
