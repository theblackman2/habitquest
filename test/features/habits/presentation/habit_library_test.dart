import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/theme/app_theme.dart';
import 'package:habitquest/features/habits/application/habit_services.dart';
import 'package:habitquest/features/habits/domain/habit_models.dart';
import 'package:habitquest/features/habits/presentation/habit_details_screen.dart';
import 'package:habitquest/features/habits/presentation/habit_library_screen.dart';
import 'package:habitquest/features/history/application/habit_history_service.dart';
import 'package:habitquest/l10n/app_localizations.dart';

void main() {
  testWidgets('searches and filters the habit library', (tester) async {
    String? opened;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allHabitsProvider.overrideWith(
            (ref) => Stream.value([
              _aggregate('read', 'Read', HabitType.binary),
              _aggregate('water', 'Drink water', HabitType.numeric),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: HabitQuestAccent.violet,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HabitLibraryScreen(onOpenHabit: (id) => opened = id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    await tester.enterText(find.byType(SearchBar), 'water');
    await tester.pump();
    expect(find.text('Read'), findsNothing);
    expect(find.text('Drink water'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    expect(opened, 'water');
  });

  testWidgets('localizes habit details instead of exposing enum names', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitByIdProvider('read').overrideWith(
            (ref) async => _aggregate('read', 'Lire', HabitType.binary),
          ),
          habitHistoryProvider(
            'read',
          ).overrideWith((ref) => const AsyncData(null)),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          theme: buildAppTheme(
            brightness: Brightness.light,
            accent: HabitQuestAccent.violet,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HabitDetailsScreen(habitId: 'read', onEdit: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Type de suivi: Oui ou non'), findsOneWidget);
    expect(find.text('Statut: Active'), findsOneWidget);
    expect(find.text('Planification: Tous les jours'), findsOneWidget);
    expect(find.textContaining('HabitScheduleType'), findsNothing);
  });
}

HabitAggregate _aggregate(String id, String name, HabitType type) {
  final now = DateTime.utc(2026, 8, 5);
  final habit = Habit(
    id: id,
    name: name,
    type: type,
    iconCode: 'flag',
    colorValue: 0xFF6C5CE7,
    difficulty: HabitDifficulty.easy,
    targetValue: type == HabitType.numeric ? 8 : null,
    unit: type == HabitType.numeric ? 'glasses' : null,
    startDate: LocalDate(2026, 8, 5),
    status: HabitStatus.active,
    createdAt: now,
    updatedAt: now,
  );
  return HabitAggregate(
    habit: habit,
    schedule: HabitSchedule.daily(
      id: 'schedule-$id',
      habitId: id,
      timezoneId: 'Africa/Kinshasa',
    ),
  );
}
