import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/sharing/application/badge_card_renderer.dart';
import 'package:habitquest/features/sharing/domain/badge_share_card.dart';
import 'package:habitquest/features/sharing/presentation/badge_share_card.dart';

void main() {
  testWidgets('renders a privacy-safe badge card as PNG', (tester) async {
    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          brightness: Brightness.light,
          accent: HabitQuestAccent.violet,
          reducedMotion: true,
        ),
        home: Center(
          child: SizedBox.square(
            dimension: 360,
            child: BadgeShareCard(
              boundaryKey: boundaryKey,
              data: BadgeShareCardData(
                badgeTitle: 'First Step',
                badgeDescription: 'Complete your first habit',
                rarityLabel: 'common',
                levelLabel: 'Level 2',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final png = await tester.runAsync(
      () => const BadgeCardRenderer().renderPng(boundaryKey, pixelRatio: 1),
    );

    expect(png?.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    expect(find.textContaining('Level 2'), findsOneWidget);
    expect(find.textContaining('habit-'), findsNothing);
  });
}
