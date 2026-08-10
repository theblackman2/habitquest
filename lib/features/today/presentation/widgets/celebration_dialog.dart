import 'package:flutter/material.dart';

import '../../../../app/theme/design_tokens.dart';
import '../../../../l10n/app_localizations.dart';

class CelebrationDialog extends StatelessWidget {
  const CelebrationDialog({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      content: TweenAnimationBuilder<double>(
        duration: context.motion.celebration,
        tween: Tween(begin: 0.92, end: 1),
        builder: (context, value, child) => Transform.scale(
          scale: value,
          child: Opacity(opacity: value, child: child),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: context.habitQuestColors.experience),
            SizedBox(height: context.spacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: context.spacing.sm),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.celebrationContinue),
        ),
      ],
    );
  }
}
