import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class CompletionFeedbackService {
  Future<void> play({required bool haptics, required bool sound});
}

final class SystemCompletionFeedbackService
    implements CompletionFeedbackService {
  const SystemCompletionFeedbackService();

  @override
  Future<void> play({required bool haptics, required bool sound}) async {
    if (haptics) await HapticFeedback.lightImpact();
    if (sound) await SystemSound.play(SystemSoundType.click);
  }
}

final completionFeedbackServiceProvider = Provider<CompletionFeedbackService>(
  (ref) => const SystemCompletionFeedbackService(),
);
