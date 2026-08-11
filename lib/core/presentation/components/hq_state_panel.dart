import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';
import 'hq_button.dart';

class HqStatePanel extends StatelessWidget {
  const HqStatePanel({
    required this.icon,
    this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Padding(
        padding: EdgeInsets.all(context.spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            SizedBox(height: context.spacing.lg),
            if (title != null) ...[
              Text(
                title!,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.spacing.sm),
            ],
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (actionLabel case final actionLabel?) ...[
              SizedBox(height: context.spacing.xl),
              HqButton(
                label: actionLabel,
                onPressed: onAction,
                variant: HqButtonVariant.secondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class HqLoadingPanel extends StatelessWidget {
  const HqLoadingPanel({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: label,
      child: Padding(
        padding: EdgeInsets.all(context.spacing.xl),
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
