import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/foundation/presentation/foundation_screen.dart';
import 'application.dart';

/// Root widget for the HabitQuest application.
class HabitQuestApp extends ConsumerWidget {
  const HabitQuestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initialization = ref.watch(appInitializationProvider);

    return MaterialApp(
      title: 'HabitQuest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C5CE7)),
        useMaterial3: true,
      ),
      home: initialization.when(
        data: (_) => const FoundationScreen(),
        error: (_, _) => _InitializationError(
          onRetry: () => ref.invalidate(appInitializationProvider),
        ),
        loading: () => const _InitializationProgress(),
      ),
    );
  }
}

class _InitializationProgress extends StatelessWidget {
  const _InitializationProgress();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _InitializationError extends StatelessWidget {
  const _InitializationError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('HabitQuest could not start.'),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
