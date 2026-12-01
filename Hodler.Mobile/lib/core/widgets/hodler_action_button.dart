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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final disabled = onPressed == null;

    // The foreground has to be spelled out: the text themes carry an explicit
    // colour, so inheriting it would paint dark-on-dark in one theme and
    // light-on-light in the other.
    final Color background;
    final Color foreground;
    if (isDestructive) {
      background = scheme.errorContainer;
      foreground = scheme.onErrorContainer;
    } else if (isPrimary) {
      background = scheme.primary;
      foreground = scheme.onPrimary;
    } else {
      background = Colors.transparent;
      foreground = scheme.onSurface;
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.06),
          disabledForegroundColor: scheme.onSurfaceVariant,
          elevation: 0,
          side: isPrimary || isDestructive
              ? BorderSide.none
              : BorderSide(color: scheme.outline),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                text,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: disabled ? scheme.onSurfaceVariant : foreground,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
