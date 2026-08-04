import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/app/theme/design_tokens.dart';
import 'package:habitquest/core/presentation/components/hq_button.dart';
import 'package:habitquest/core/presentation/components/hq_progress.dart';

void main() {
  testWidgets('exposes design tokens and accessible component states', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          brightness: Brightness.light,
          accent: HabitQuestAccent.violet,
          reducedMotion: false,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              expect(context.spacing.lg, 16);
              expect(context.radii.large, 16);
              expect(context.motion.medium, const Duration(milliseconds: 300));
              return const Column(
                children: [
                  HqButton(label: 'Save', isLoading: true, onPressed: null),
                  HqProgressRing(value: 0.75, label: 'Daily progress'),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
    expect(find.text('75%'), findsOneWidget);

    final semantics = tester.getSemantics(find.byType(HqButton));
    expect(semantics.label, contains('Save'));
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  test('reduced motion zeroes all shared motion durations', () {
    final motion = AppMotion.standard(reducedMotion: true);

    expect(motion.fast, Duration.zero);
    expect(motion.medium, Duration.zero);
    expect(motion.celebration, Duration.zero);
  });
}
