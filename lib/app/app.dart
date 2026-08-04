import 'package:flutter/material.dart';

import '../features/foundation/presentation/foundation_screen.dart';

/// Root widget for the HabitQuest application.
class HabitQuestApp extends StatelessWidget {
  const HabitQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HabitQuest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C5CE7)),
        useMaterial3: true,
      ),
      home: const FoundationScreen(),
    );
  }
}
