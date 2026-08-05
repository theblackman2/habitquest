import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/habit_models.dart';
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
  HabitType? _type;

  @override
  Widget build(BuildContext context) {
    if (_type == HabitType.binary) {
      return BinaryHabitFormScreen(onSaved: widget.onSaved);
    }
    if (_type == HabitType.numeric) {
      return NumericHabitFormScreen(onSaved: widget.onSaved);
    }
    if (_type == HabitType.timed) {
      return TimedHabitFormScreen(onSaved: widget.onSaved);
    }
    if (_type == HabitType.avoidance) {
      return AvoidanceHabitFormScreen(onSaved: widget.onSaved);
    }
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.createHabitTitle)),
      body: ListView(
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
            onTap: () => setState(() => _type = HabitType.binary),
          ),
          ListTile(
            leading: const Icon(Icons.numbers_rounded),
            title: Text(s.numericHabit),
            subtitle: Text(s.numericHabitDescription),
            onTap: () => setState(() => _type = HabitType.numeric),
          ),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: Text(s.timedHabit),
            subtitle: Text(s.timedHabitDescription),
            onTap: () => setState(() => _type = HabitType.timed),
          ),
          ListTile(
            leading: const Icon(Icons.shield_outlined),
            title: Text(s.avoidanceHabit),
            subtitle: Text(s.avoidanceHabitDescription),
            onTap: () => setState(() => _type = HabitType.avoidance),
          ),
        ],
      ),
    );
  }
}
