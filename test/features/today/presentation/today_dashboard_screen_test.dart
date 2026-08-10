import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/today/application/today_dashboard_service.dart';
import 'package:habitquest/features/today/domain/today_dashboard.dart';
import 'package:habitquest/features/today/presentation/today_dashboard_screen.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('shows the localized greeting, date, and empty action', (
    tester,
  ) async {
    var addPressed = false;
    await _pumpDashboard(
      tester,
      dashboard: TodayDashboard(
        date: LocalDate(2026, 8, 10),
        sections: {
          for (final section in TodaySection.values)
            section: <HabitAggregate>[],
        },
      ),
      onAddHabit: () => addPressed = true,
    );

    expect(find.text('Good morning'), findsOneWidget);
    expect(find.textContaining('August 10, 2026'), findsOneWidget);
    expect(find.text('Your journey starts here'), findsOneWidget);
    await tester.tap(find.text('Create my first habit'));
    expect(addPressed, isTrue);
  });

  testWidgets('renders only non-empty dashboard sections', (tester) async {
    final aggregate = _aggregate();
    String? opened;
    await _pumpDashboard(
      tester,
      dashboard: TodayDashboard(
        date: LocalDate(2026, 8, 10),
        sections: {
          TodaySection.morning: [aggregate],
          TodaySection.afternoon: const [],
          TodaySection.evening: const [],
          TodaySection.anytime: const [],
        },
      ),
      onOpenHabit: (id) => opened = id,
    );

    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Afternoon'), findsNothing);
    await tester.tap(find.text('Read'));
    expect(opened, 'habit-1');
  });
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required TodayDashboard dashboard,
  VoidCallback? onAddHabit,
  ValueChanged<String>? onOpenHabit,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentLocalDateTimeProvider.overrideWithValue(
          DateTime(2026, 8, 10, 9),
        ),
        todayDashboardProvider.overrideWithValue(AsyncData(dashboard)),
      ],
      child: MaterialApp(
        theme: buildAppTheme(
          brightness: Brightness.light,
          accent: HabitQuestAccent.violet,
          reducedMotion: true,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TodayDashboardScreen(
          onAddHabit: onAddHabit ?? () {},
          onOpenHabit: onOpenHabit ?? (_) {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

HabitAggregate _aggregate() {
  final instant = DateTime.utc(2026, 8, 1);
  final habit = Habit(
    id: 'habit-1',
    name: 'Read',
    type: HabitType.binary,
    iconCode: 'book',
    colorValue: 0xFF6C5CE7,
    difficulty: HabitDifficulty.easy,
    startDate: LocalDate(2026, 8, 1),
    status: HabitStatus.active,
    createdAt: instant,
    updatedAt: instant,
  );
  return HabitAggregate(
    habit: habit,
    schedule: HabitSchedule.daily(
      id: 'schedule-1',
      habitId: habit.id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}
