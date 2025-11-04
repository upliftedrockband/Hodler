import 'package:flutter/material.dart';
import 'package:identity_demo/core/theme/app_theme_extensions.dart';

class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final insets = context.insets;
    final radii = context.radii;
    final resolvedPadding = padding ?? insets.lg;
    final resolvedRadius = borderRadius ?? radii.md;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(resolvedRadius),
        border: Border.all(color: theme.colorScheme.surface, width: 2),
      ),
      child: Padding(padding: resolvedPadding, child: child),
    );
  }
}
