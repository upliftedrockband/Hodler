import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';

class ContentWrapper extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;

  const ContentWrapper({super.key, required this.child, this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor ?? context.theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(context.radii.md),
      ),
      child: child,
    );
  }
}