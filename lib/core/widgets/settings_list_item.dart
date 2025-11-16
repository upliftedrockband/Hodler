import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';

/// A list item widget for settings with an icon, title, optional trailing value, and chevron
class SettingsListItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingValue;
  final VoidCallback? onTap;
  final Color? iconColor;

  const SettingsListItem({
    super.key,
    required this.icon,
    required this.title,
    this.trailingValue,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radii.sm),
      child: Padding(
        padding: context.insets.md,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: (iconColor ?? Theme.of(context).colorScheme.primary)
                    .withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                color: iconColor ?? Theme.of(context).colorScheme.primary,
                size: UiConstants.iconSizeMd,
              ),
            ),
            Gaps.gapW16,
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:
                          iconColor ?? Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            if (trailingValue != null) ...[
              Text(
                trailingValue!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSecondary,
                    ),
              ),
              Gaps.gapW4,
            ],
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.onSecondary.withOpacity(0.5),
              size: UiConstants.iconSizeMd,
            ),
          ],
        ),
      ),
    );
  }
}
