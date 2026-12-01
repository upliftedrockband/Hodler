import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// The shared card shape of the insights page: one glass surface, one title,
/// optionally a line of context, then the card's own content.
///
/// Every section uses it so the page reads as one surface with sections rather
/// than a stack of differently built boxes. Cards are never nested: content
/// that needs grouping inside a card uses dividers or typography.
class InsightsCard extends StatelessWidget {
  final String title;
  final String? description;
  final Widget child;
  final IconData icon;

  const InsightsCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return GlassCard(
      padding: EdgeInsets.all(context.spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppThemes.primaryTextColor(context)),
              SizedBox(width: context.spacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 17),
                ),
              ),
            ],
          ),
          if (description != null) ...[
            SizedBox(height: context.spacing.sm),
            Text(
              description!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
          SizedBox(height: context.spacing.lg),
          child,
        ],
      ),
    );
  }
}

/// A small uppercase label over a numeric or textual value, used for the
/// statistics rows inside the insights cards.
class InsightsStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final TextAlign valueAlignment;

  const InsightsStat({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.valueAlignment = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: valueAlignment == TextAlign.end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          textAlign: valueAlignment,
          textDirection: TextDirection.ltr,
          style: AppThemes.mono(
            14,
            valueColor ?? cs.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
