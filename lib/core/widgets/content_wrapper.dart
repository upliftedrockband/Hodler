import 'package:flutter/material.dart';
import 'package:identity_demo/core/theme/app_theme_extensions.dart';

class ContentWrapper extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;

  const ContentWrapper({super.key, required this.child, this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor ?? Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(context.radii.md),
      ),
      child: Padding(
        padding: context.insets.lg,
        child: child,
      ),
    );
  }
}
