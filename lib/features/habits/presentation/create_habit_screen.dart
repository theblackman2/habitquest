import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'binary_habit_form_screen.dart';
import 'numeric_habit_form_screen.dart';

class CreateHabitScreen extends StatefulWidget {
  const CreateHabitScreen({required this.onSaved, super.key});
  final VoidCallback onSaved;

  @override
  State<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends State<CreateHabitScreen> {
  bool? _numeric;

  @override
  Widget build(BuildContext context) {
    if (_numeric == false) {
      return BinaryHabitFormScreen(onSaved: widget.onSaved);
    }
    if (_numeric == true) {
      return NumericHabitFormScreen(onSaved: widget.onSaved);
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
            onTap: () => setState(() => _numeric = false),
          ),
          ListTile(
            leading: const Icon(Icons.numbers_rounded),
            title: Text(s.numericHabit),
            subtitle: Text(s.numericHabitDescription),
            onTap: () => setState(() => _numeric = true),
          ),
        ],
      ),
    );
  }
}
