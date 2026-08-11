import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'binary_habit_form_screen.dart';
import 'avoidance_habit_form_screen.dart';
import 'numeric_habit_form_screen.dart';
import 'timed_habit_form_screen.dart';

class CreateHabitScreen extends StatefulWidget {
  const CreateHabitScreen({required this.onSaved, super.key});
  final VoidCallback onSaved;

  @override
  State<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends State<CreateHabitScreen> {
  void _openForm(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(context.spacing.lg),
          children: [
            Text(
              s.chooseTrackingType,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline_rounded),
              title: Text(s.binaryHabit),
              subtitle: Text(s.binaryHabitDescription),
              onTap: () =>
                  _openForm(BinaryHabitFormScreen(onSaved: widget.onSaved)),
            ),
            ListTile(
              leading: const Icon(Icons.numbers_rounded),
              title: Text(s.numericHabit),
              subtitle: Text(s.numericHabitDescription),
              onTap: () =>
                  _openForm(NumericHabitFormScreen(onSaved: widget.onSaved)),
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: Text(s.timedHabit),
              subtitle: Text(s.timedHabitDescription),
              onTap: () =>
                  _openForm(TimedHabitFormScreen(onSaved: widget.onSaved)),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(s.avoidanceHabit),
              subtitle: Text(s.avoidanceHabitDescription),
              onTap: () =>
                  _openForm(AvoidanceHabitFormScreen(onSaved: widget.onSaved)),
            ),
          ],
        ),
      ),
    );
  }
}
