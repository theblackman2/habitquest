import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class OnboardingRepository {
  Future<bool> isCompleted();

  Future<void> setCompleted(bool completed);
}

final class SharedPreferencesOnboardingRepository
    implements OnboardingRepository {
  static const _completedKey = 'onboarding_completed';

  @override
  Future<bool> isCompleted() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_completedKey) ?? false;
  }

  @override
  Future<void> setCompleted(bool completed) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_completedKey, completed);
  }
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => SharedPreferencesOnboardingRepository(),
);

final onboardingControllerProvider =
    AsyncNotifierProvider<OnboardingController, bool>(OnboardingController.new);

final class OnboardingController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    return ref.watch(onboardingRepositoryProvider).isCompleted();
  }

  Future<void> complete() async {
    final previous = state;
    state = const AsyncData(true);
    try {
      await ref.read(onboardingRepositoryProvider).setCompleted(true);
    } catch (error, stackTrace) {
      state = previous;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
