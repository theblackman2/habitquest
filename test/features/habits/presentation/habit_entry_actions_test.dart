import 'package:dayforge/app/theme/app_theme.dart';
import 'package:dayforge/features/habits/application/habit_services.dart';
import 'package:dayforge/features/habits/domain/habit_models.dart';
import 'package:dayforge/features/habits/presentation/habit_entry_actions.dart';
import 'package:dayforge/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses compact, consistently spaced root entry sheet', (
    tester,
  ) async {
    final date = LocalDate(2026, 8, 10);
    final entry = HabitEntry(
      id: 'entry-1',
      habitId: 'habit-1',
      logicalDate: date,
      status: HabitEntryStatus.completed,
      createdAt: DateTime.utc(2026, 8, 10, 8),
      updatedAt: DateTime.utc(2026, 8, 10, 8),
    );
    final key = (habitId: 'habit-1', date: date);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [habitEntryProvider(key).overrideWith((ref) async => entry)],
        child: MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.dark,
            accent: DayforgeAccent.pink,
            reducedMotion: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            bottomNavigationBar: const SizedBox(
              key: Key('shell-navigation'),
              height: 80,
            ),
            body: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  body: HabitEntryActionsButton(habitId: 'habit-1', date: date),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Manage entry'));
    await tester.pumpAndSettle();

    final noteField = tester.widget<TextField>(
      find.byKey(const Key('entry-note-field')),
    );
    expect(noteField.minLines, 1);
    expect(noteField.maxLines, 3);
    expect(noteField.decoration?.filled, isTrue);
    expect(noteField.decoration?.border, isA<OutlineInputBorder>());

    final actions = tester.getRect(
      find.byKey(const Key('entry-status-actions')),
    );
    final save = tester.getRect(find.byKey(const Key('entry-save-note')));
    final undo = tester.getRect(find.byKey(const Key('entry-undo')));
    expect(save.top - actions.bottom, 24);
    expect(undo.top - save.bottom, 8);

    final sheet = tester.getRect(find.byType(BottomSheet));
    final navigation = tester.getRect(
      find.byKey(const Key('shell-navigation')),
    );
    expect(sheet.bottom, greaterThan(navigation.top));
    expect(tester.takeException(), isNull);
  });
}
