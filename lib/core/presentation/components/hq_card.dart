import 'package:flutter/material.dart';

import '../../../app/theme/design_tokens.dart';

class HqCard extends StatelessWidget {
  const HqCard({
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(context.radii.large),
    );
    return Card(
      color: backgroundColor,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(
          padding: padding ?? EdgeInsets.all(context.spacing.lg),
          child: child,
        ),
      ),
    );
  }
}
