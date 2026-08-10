import 'package:flutter/material.dart';

enum HqButtonVariant { primary, secondary, text, destructive }

class HqButton extends StatelessWidget {
  const HqButton({
    required this.label,
    required this.onPressed,
    this.variant = HqButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final HqButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else if (icon case final icon?)
          Icon(icon, size: 20),
        if (isLoading || icon != null) const SizedBox(width: 8),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );

    return Semantics(
      button: true,
      enabled: effectiveOnPressed != null,
      label: label,
      excludeSemantics: true,
      child: switch (variant) {
        HqButtonVariant.primary => FilledButton(
          onPressed: effectiveOnPressed,
          style: style,
          child: child,
        ),
        HqButtonVariant.secondary => FilledButton.tonal(
          onPressed: effectiveOnPressed,
          style: style,
          child: child,
        ),
        HqButtonVariant.text => TextButton(
          onPressed: effectiveOnPressed,
          style: style,
          child: child,
        ),
        HqButtonVariant.destructive => FilledButton(
          onPressed: effectiveOnPressed,
          style: style.copyWith(
            backgroundColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.error,
            ),
            foregroundColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.onError,
            ),
          ),
          child: child,
        ),
      },
    );
  }
}
