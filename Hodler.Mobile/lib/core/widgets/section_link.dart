import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// A compact navigation action that sits at the end of a section header, such
/// as "See all" above the connected wallets.
///
/// The label keeps the accent colour and a chevron that mirrors in RTL. The
/// whole 48 dp area is tappable even though the text is small.
class SectionLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const SectionLink({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = AppThemes.primaryTextColor(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(context.radii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radii.sm),
        hoverColor: AppThemes.primary.withValues(alpha: 0.08),
        splashColor: AppThemes.primary.withValues(alpha: 0.12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: context.theme.textTheme.labelMedium?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                  size: 18,
                  color: accent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
