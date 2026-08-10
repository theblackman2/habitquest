import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const supportedLanguageCodes = {'en', 'fr'};

abstract interface class LocaleRepository {
  Future<Locale?> load();

  Future<void> save(Locale? locale);
}

final class SharedPreferencesLocaleRepository implements LocaleRepository {
  static const _localeKey = 'app_locale';

  @override
  Future<Locale?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final languageCode = preferences.getString(_localeKey);
    if (languageCode == null ||
        !supportedLanguageCodes.contains(languageCode)) {
      return null;
    }
    return Locale(languageCode);
  }

  @override
  Future<void> save(Locale? locale) async {
    final preferences = await SharedPreferences.getInstance();
    if (locale == null) {
      await preferences.remove(_localeKey);
      return;
    }
    await preferences.setString(_localeKey, locale.languageCode);
  }
}

final localeRepositoryProvider = Provider<LocaleRepository>(
  (ref) => SharedPreferencesLocaleRepository(),
);

final localeControllerProvider =
    AsyncNotifierProvider<LocaleController, Locale?>(LocaleController.new);

final class LocaleController extends AsyncNotifier<Locale?> {
  @override
  Future<Locale?> build() {
    return ref.watch(localeRepositoryProvider).load();
  }

  Future<void> setLocale(Locale? locale) async {
    if (locale != null &&
        !supportedLanguageCodes.contains(locale.languageCode)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported locale');
    }

    final previous = state;
    state = AsyncData(locale);
    try {
      await ref.read(localeRepositoryProvider).save(locale);
    } catch (error, stackTrace) {
      state = previous;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
