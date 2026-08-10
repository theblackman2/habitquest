import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../habits/application/habit_services.dart';

class DeepLinkCompletionScreen extends ConsumerStatefulWidget {
  const DeepLinkCompletionScreen({
    required this.habitId,
    required this.onDone,
    super.key,
  });

  final String habitId;
  final VoidCallback onDone;

  @override
  ConsumerState<DeepLinkCompletionScreen> createState() =>
      _DeepLinkCompletionScreenState();
}

class _DeepLinkCompletionScreenState
    extends ConsumerState<DeepLinkCompletionScreen> {
  Object? _error;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _complete();
  }

  Future<void> _complete() async {
    setState(() {
      _error = null;
      _completed = false;
    });
    try {
      await ref
          .read(completionServiceProvider)
          .completeBinary(
            habitId: widget.habitId,
            logicalDate: ref.read(currentLocalDateProvider),
          );
      if (mounted) setState(() => _completed = true);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.completeHabit)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _completed
                ? _Result(
                    icon: Icons.check_circle_rounded,
                    title: strings.completionRecorded,
                    actionLabel: strings.today,
                    onPressed: widget.onDone,
                  )
                : _error != null
                ? _Result(
                    icon: Icons.error_outline_rounded,
                    title: strings.errorStateDescription,
                    actionLabel: strings.tryAgain,
                    onPressed: _complete,
                  )
                : Semantics(
                    label: strings.completeHabit,
                    child: const CircularProgressIndicator(),
                  ),
          ),
        ),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.icon,
    required this.title,
    required this.actionLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 24),
        FilledButton(onPressed: onPressed, child: Text(actionLabel)),
      ],
    );
  }
}
