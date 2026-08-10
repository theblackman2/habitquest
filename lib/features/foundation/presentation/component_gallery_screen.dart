import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../core/presentation/components/hq_progress.dart';
import '../../../core/presentation/components/hq_state_panel.dart';
import '../../../l10n/app_localizations.dart';

class ComponentGalleryScreen extends StatelessWidget {
  const ComponentGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.componentGallery)),
      body: ListView(
        padding: EdgeInsets.all(context.spacing.lg),
        children: [
          Wrap(
            spacing: context.spacing.sm,
            runSpacing: context.spacing.sm,
            children: [
              HqButton(label: strings.primaryAction, onPressed: () {}),
              HqButton(
                label: strings.secondaryAction,
                variant: HqButtonVariant.secondary,
                onPressed: () {},
              ),
              HqButton(
                label: strings.destructiveAction,
                variant: HqButtonVariant.destructive,
                onPressed: () {},
              ),
              HqButton(
                label: strings.loading,
                isLoading: true,
                onPressed: () {},
              ),
            ],
          ),
          SizedBox(height: context.spacing.xl),
          HqCard(
            child: Row(
              children: [
                HqProgressRing(value: 0.72, label: strings.dailyProgress),
                SizedBox(width: context.spacing.lg),
                Expanded(
                  child: ExperienceBar(
                    current: 1240,
                    target: 1500,
                    label: strings.experienceProgress,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.spacing.lg),
          HqCard(
            backgroundColor: context.habitQuestColors.successSurface,
            child: HqStatePanel(
              icon: Icons.flag_rounded,
              title: strings.emptyStateTitle,
              message: strings.emptyStateDescription,
              actionLabel: strings.primaryAction,
              onAction: () {},
            ),
          ),
          SizedBox(height: context.spacing.lg),
          HqStatePanel(
            icon: Icons.error_outline_rounded,
            title: strings.errorStateTitle,
            message: strings.errorStateDescription,
            actionLabel: strings.tryAgain,
            onAction: () {},
          ),
        ],
      ),
    );
  }
}
