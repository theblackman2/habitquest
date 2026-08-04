import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/habitquest_mark.dart';
import '../../../l10n/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.onFinished, super.key});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;
    _timer = Timer(context.motion.medium, widget.onFinished);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final palette = context.habitQuestColors;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.questStart, palette.questEnd],
          ),
        ),
        child: SizedBox.expand(
          child: SafeArea(
            child: Center(
              child: TweenAnimationBuilder<double>(
                duration: context.motion.medium,
                tween: Tween(begin: 0.85, end: 1),
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  child: Opacity(opacity: scale, child: child),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HabitQuestMark(size: 112),
                    SizedBox(height: context.spacing.xl),
                    Text(
                      strings.appName,
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    SizedBox(height: context.spacing.sm),
                    Text(
                      strings.splashTagline,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
