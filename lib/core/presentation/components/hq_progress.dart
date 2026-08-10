import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';

class HqProgressRing extends StatelessWidget {
  const HqProgressRing({
    required this.value,
    required this.label,
    this.size = 88,
    super.key,
  });

  final double value;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final normalized = value.clamp(0.0, 1.0);
    return Semantics(
      label: label,
      value: '${(normalized * 100).round()}%',
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: normalized,
                strokeWidth: 8,
                strokeCap: StrokeCap.round,
              ),
            ),
            ExcludeSemantics(
              child: Text(
                '${(normalized * 100).round()}%',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExperienceBar extends StatelessWidget {
  const ExperienceBar({
    required this.current,
    required this.target,
    required this.label,
    super.key,
  });

  final int current;
  final int target;
  final String label;

  @override
  Widget build(BuildContext context) {
    final value = target <= 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
    return Semantics(
      label: label,
      value: '$current / $target',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              '$current / $target XP',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          SizedBox(height: context.spacing.sm),
          LinearProgressIndicator(
            value: value,
            minHeight: 10,
            borderRadius: BorderRadius.circular(context.radii.small),
            color: context.habitQuestColors.experience,
          ),
        ],
      ),
    );
  }
}
