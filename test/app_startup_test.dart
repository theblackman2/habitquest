import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/app/app.dart';

void main() {
  testWidgets('starts with the HabitQuest application shell', (tester) async {
    await tester.pumpWidget(const HabitQuestApp());

    expect(find.text('HabitQuest'), findsOneWidget);
    expect(find.textContaining('pushed the button'), findsNothing);
  });
}
