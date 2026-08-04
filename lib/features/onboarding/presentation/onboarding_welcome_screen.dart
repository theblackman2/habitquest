import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/habitquest_mark.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../l10n/app_localizations.dart';

class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.spacing.xl),
          child: Column(
            children: [
              const Spacer(),
              const HabitQuestMark(),
              SizedBox(height: context.spacing.xxl),
              Text(
                strings.onboardingWelcomeTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.spacing.md),
              Text(
                strings.onboardingWelcomeDescription,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              HqButton(
                label: strings.continueAction,
                onPressed: onContinue,
                icon: Icons.arrow_forward_rounded,
                expand: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
