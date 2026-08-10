import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';
import '../domain/badge_share_card.dart';

class BadgeShareCard extends StatelessWidget {
  const BadgeShareCard({
    required this.data,
    required this.boundaryKey,
    super.key,
  });

  final BadgeShareCardData data;
  final GlobalKey boundaryKey;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: boundaryKey,
      child: AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF5B4FD8), Color(0xFF9C67E8)],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(context.spacing.xl),
            child: DefaultTextStyle(
              style: Theme.of(
                context,
              ).textTheme.bodyLarge!.copyWith(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                      ),
                      SizedBox(width: context.spacing.sm),
                      const Text('HABITQUEST'),
                    ],
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: Colors.amber,
                    size: 72,
                  ),
                  SizedBox(height: context.spacing.md),
                  Text(
                    data.badgeTitle,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: context.spacing.sm),
                  Text(data.badgeDescription),
                  const Spacer(),
                  Text(
                    '${data.rarityLabel.toUpperCase()} · ${data.levelLabel}',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
