import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/design_tokens.dart';
import '../../../core/presentation/components/hq_card.dart';
import '../../../l10n/app_localizations.dart';
import '../application/notification_permission_controller.dart';
import '../domain/notification_permission_service.dart';

class NotificationPermissionPanel extends ConsumerStatefulWidget {
  const NotificationPermissionPanel({super.key});

  @override
  ConsumerState<NotificationPermissionPanel> createState() =>
      _NotificationPermissionPanelState();
}

class _NotificationPermissionPanelState
    extends ConsumerState<NotificationPermissionPanel>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(notificationPermissionControllerProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final permission = ref.watch(notificationPermissionControllerProvider);
    return Semantics(
      liveRegion: true,
      child: HqCard(
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        child: permission.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _PermissionContent(
            icon: Icons.notifications_off_outlined,
            title: strings.notificationPermissionUnavailableTitle,
            description: strings.notificationPermissionUnavailableDescription,
            actionLabel: strings.tryAgain,
            onAction: () => ref
                .read(notificationPermissionControllerProvider.notifier)
                .refresh(),
          ),
          data: (status) => switch (status) {
            NotificationPermissionStatus.notRequested => _PermissionContent(
              icon: Icons.notifications_active_outlined,
              title: strings.notificationPermissionTitle,
              description: strings.notificationPermissionEducation,
              actionLabel: strings.allowNotifications,
              onAction: () => ref
                  .read(notificationPermissionControllerProvider.notifier)
                  .request(),
            ),
            NotificationPermissionStatus.granted => _PermissionContent(
              icon: Icons.notifications_active_rounded,
              title: strings.notificationPermissionGrantedTitle,
              description: strings.notificationPermissionGrantedDescription,
            ),
            NotificationPermissionStatus.denied => _PermissionContent(
              icon: Icons.notifications_off_rounded,
              title: strings.notificationPermissionDeniedTitle,
              description: strings.notificationPermissionDeniedDescription,
              actionLabel: strings.openDeviceSettings,
              onAction: () => ref
                  .read(notificationPermissionControllerProvider.notifier)
                  .openSettings(),
            ),
            NotificationPermissionStatus.unavailable => _PermissionContent(
              icon: Icons.notifications_off_outlined,
              title: strings.notificationPermissionUnavailableTitle,
              description: strings.notificationPermissionUnavailableDescription,
            ),
          },
        ),
      ),
    );
  }
}

class _PermissionContent extends StatelessWidget {
  const _PermissionContent({
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.onSecondaryContainer),
        SizedBox(width: context.spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              SizedBox(height: context.spacing.xs),
              Text(description),
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: context.spacing.sm),
                FilledButton.tonal(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
