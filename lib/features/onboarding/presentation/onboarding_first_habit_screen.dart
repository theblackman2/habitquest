import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../application/onboarding_controller.dart';

class OnboardingFirstHabitScreen extends ConsumerStatefulWidget {
  const OnboardingFirstHabitScreen({
    required this.onCreateHabit,
    required this.onExplore,
    super.key,
  });

  final VoidCallback onCreateHabit;
  final VoidCallback onExplore;

  @override
  ConsumerState<OnboardingFirstHabitScreen> createState() =>
      _OnboardingFirstHabitScreenState();
}

class _OnboardingFirstHabitScreenState
    extends ConsumerState<OnboardingFirstHabitScreen> {
  bool _isCompleting = false;

  Future<void> _finish(VoidCallback destination) async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);
    try {
      await ref.read(onboardingControllerProvider.notifier).complete();
      if (mounted) destination();
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.spacing.xl),
          child: Column(
            children: [
              SizedBox(height: context.spacing.xl),
              Icon(
                Icons.flag_circle_rounded,
                size: 112,
                color: Theme.of(context).colorScheme.primary,
              ),
              SizedBox(height: context.spacing.xl),
              Text(
                strings.firstHabitTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.spacing.md),
              Text(
                strings.firstHabitDescription,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.spacing.xl),
              HqCard(
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded),
                    SizedBox(width: context.spacing.md),
                    Expanded(child: Text(strings.firstHabitTip)),
                  ],
                ),
              ),
              SizedBox(height: context.spacing.xl),
              HqButton(
                label: strings.createFirstHabit,
                onPressed: _isCompleting
                    ? null
                    : () => _finish(widget.onCreateHabit),
                icon: Icons.add_rounded,
                expand: true,
              ),
              HqButton(
                label: strings.exploreFirst,
                variant: HqButtonVariant.text,
                onPressed: _isCompleting
                    ? null
                    : () => _finish(widget.onExplore),
                expand: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
