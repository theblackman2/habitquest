import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/router.dart';

void main() {
  testWidgets('navigates between primary shell destinations', (tester) async {
    final router = createAppRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);

    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/calendar');
    expect(find.text('Calendar'), findsWidgets);
  });

  testWidgets('resolves the typed habit deep-link contract', (tester) async {
    final router = createAppRouter(initialLocation: '/habit/habit-123');
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Habit'), findsWidgets);
    expect(find.text('habit-123'), findsOneWidget);
  });

  testWidgets('renders a safe route error for unknown locations', (
    tester,
  ) async {
    final router = createAppRouter(initialLocation: '/not-a-route');
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('This destination is unavailable.'), findsOneWidget);
  });
}
