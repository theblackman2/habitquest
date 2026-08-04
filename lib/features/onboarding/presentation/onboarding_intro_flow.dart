import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_button.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../core/presentation/components/hq_progress.dart';
import '../../../l10n/app_localizations.dart';

class OnboardingIntroFlow extends StatefulWidget {
  const OnboardingIntroFlow({
    required this.onFinished,
    required this.onSkip,
    super.key,
  });

  final VoidCallback onFinished;
  final VoidCallback onSkip;

  @override
  State<OnboardingIntroFlow> createState() => _OnboardingIntroFlowState();
}

class _OnboardingIntroFlowState extends State<OnboardingIntroFlow> {
  static const _pageCount = 3;

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pageCount - 1) {
      widget.onFinished();
      return;
    }
    _controller.nextPage(
      duration: context.motion.medium,
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_page == 0) return;
    _controller.previousPage(
      duration: context.motion.medium,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final pages = [
      _IntroPage(
        illustration: const _GrowthIllustration(),
        title: strings.onboardingWelcomeTitle,
        description: strings.onboardingWelcomeDescription,
      ),
      _IntroPage(
        illustration: const _ProgressionIllustration(),
        title: strings.onboardingGameTitle,
        description: strings.onboardingGameDescription,
      ),
      _IntroPage(
        illustration: const _PrivacyIllustration(),
        title: strings.onboardingPrivacyTitle,
        description: strings.onboardingPrivacyDescription,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.spacing.lg,
                context.spacing.sm,
                context.spacing.sm,
                0,
              ),
              child: Row(
                children: [
                  if (_page > 0)
                    IconButton(
                      onPressed: _back,
                      tooltip: strings.backAction,
                      icon: const Icon(Icons.arrow_back_rounded),
                    )
                  else
                    const SizedBox.square(dimension: 48),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onSkip,
                    child: Text(strings.skipAction),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (page) => setState(() => _page = page),
                children: pages,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(context.spacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    key: const Key('onboarding-step'),
                    label: strings.onboardingStep(_page + 1, _pageCount),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pageCount,
                        (index) => AnimatedContainer(
                          duration: context.motion.fast,
                          width: index == _page ? 28 : 8,
                          height: 8,
                          margin: EdgeInsets.symmetric(
                            horizontal: context.spacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: index == _page
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(
                              context.radii.small,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: context.spacing.xl),
                  HqButton(
                    label: _page == _pageCount - 1
                        ? strings.startSetupAction
                        : strings.nextAction,
                    onPressed: _next,
                    icon: Icons.arrow_forward_rounded,
                    expand: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({
    required this.illustration,
    required this.title,
    required this.description,
  });

  final Widget illustration;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: context.spacing.xl),
      child: Column(
        children: [
          SizedBox(height: context.spacing.lg),
          SizedBox(height: 280, child: Center(child: illustration)),
          SizedBox(height: context.spacing.xl),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: context.spacing.md),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _GrowthIllustration extends StatelessWidget {
  const _GrowthIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Icon(
          Icons.landscape_rounded,
          size: 230,
          color: Theme.of(context).colorScheme.primaryContainer,
        ),
        Padding(
          padding: EdgeInsets.only(bottom: context.spacing.xl),
          child: Icon(
            Icons.emoji_nature_rounded,
            size: 110,
            color: context.habitQuestColors.questEnd,
          ),
        ),
        Positioned(
          top: context.spacing.lg,
          right: context.spacing.xl,
          child: Icon(
            Icons.wb_sunny_rounded,
            size: 52,
            color: context.habitQuestColors.streak,
          ),
        ),
      ],
    );
  }
}

class _ProgressionIllustration extends StatelessWidget {
  const _ProgressionIllustration();

  @override
  Widget build(BuildContext context) {
    return HqCard(
      padding: EdgeInsets.all(context.spacing.xl),
      child: SizedBox(
        width: 260,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              size: 88,
              color: context.habitQuestColors.streak,
            ),
            SizedBox(height: context.spacing.lg),
            ExperienceBar(
              current: 720,
              target: 1000,
              label: AppLocalizations.of(context).experienceProgress,
            ),
            SizedBox(height: context.spacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MetricIcon(
                  icon: Icons.local_fire_department_rounded,
                  color: context.habitQuestColors.streak,
                ),
                _MetricIcon(
                  icon: Icons.flag_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                _MetricIcon(
                  icon: Icons.auto_awesome_rounded,
                  color: context.habitQuestColors.questEnd,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricIcon extends StatelessWidget {
  const _MetricIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.spacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color),
    );
  }
}

class _PrivacyIllustration extends StatelessWidget {
  const _PrivacyIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 190,
          height: 260,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(context.radii.extraLarge),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
              width: 4,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.all(context.spacing.xl),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_rounded,
            size: 68,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        Positioned(
          bottom: context.spacing.xl,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.spacing.lg,
              vertical: context.spacing.sm,
            ),
            decoration: BoxDecoration(
              color: context.habitQuestColors.successSurface,
              borderRadius: BorderRadius.circular(context.radii.large),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  color: context.habitQuestColors.questEnd,
                ),
                SizedBox(width: context.spacing.sm),
                Text(AppLocalizations.of(context).worksOffline),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
