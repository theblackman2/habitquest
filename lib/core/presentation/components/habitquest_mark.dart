import 'package:flutter/material.dart';

class HabitQuestMark extends StatelessWidget {
  const HabitQuestMark({this.size = 96, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      label: 'HabitQuest',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(size * 0.28),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.28),
              blurRadius: size * 0.2,
              offset: Offset(0, size * 0.08),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.shield_rounded,
              size: size * 0.68,
              color: colors.onPrimary,
            ),
            Icon(Icons.check_rounded, size: size * 0.34, color: colors.primary),
            Positioned(
              top: size * 0.12,
              right: size * 0.12,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: size * 0.22,
                color: const Color(0xFFFDCB6E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
