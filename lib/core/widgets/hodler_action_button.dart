import 'package:flutter/material.dart';

class HodlerActionButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isDestructive;
  final bool isPrimary;
  const HodlerActionButton({
    super.key,
    required this.text,
    this.icon,
    required this.onPressed,
    this.isDestructive = false,
    this.isPrimary = false,
  });
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.all(5.0),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isDestructive
              ? theme.colorScheme.errorContainer
              : isPrimary
                  ? theme.colorScheme.secondaryContainer
                  : theme.colorScheme.surfaceContainer,
          foregroundColor: isDestructive
              ? theme.colorScheme.onErrorContainer
              : isPrimary
                  ? theme.colorScheme.onSecondary
                  : theme.colorScheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Icon(icon, size: 24),
              ),
            if (icon != null) const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
