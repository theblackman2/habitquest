import 'package:flutter/material.dart';

/// Temporary landing surface used while the first product feature is built.
class FoundationScreen extends StatelessWidget {
  const FoundationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: Center(child: Text('HabitQuest'))),
    );
  }
}
