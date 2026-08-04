import 'package:flutter/material.dart';

class FoundationDestinationScreen extends StatelessWidget {
  const FoundationDestinationScreen({
    required this.title,
    required this.icon,
    this.subtitle,
    super.key,
  });

  final String title;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              if (subtitle case final subtitle?) ...[
                const SizedBox(height: 8),
                Text(subtitle),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class RouteErrorScreen extends StatelessWidget {
  const RouteErrorScreen({
    required this.location,
    required this.onGoHome,
    super.key,
  });

  final String location;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.explore_off_rounded, size: 48),
                const SizedBox(height: 16),
                Text(
                  'This destination is unavailable.',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(location, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(onPressed: onGoHome, child: const Text('Go home')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
