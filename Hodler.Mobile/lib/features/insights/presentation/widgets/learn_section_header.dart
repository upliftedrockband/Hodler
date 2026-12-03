import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// The header both learning sections share: a brand eyebrow, the section
/// title, a line of provenance, and the non-technical / technical switch.
///
/// The mockup sets the switch beside the title from 640px and stacks it full
/// width below that, so the two labels never squeeze into one line.
class LearnSectionHeader extends StatelessWidget {
  final IconData icon;
  final String eyebrow;
  final String title;
  final String subtitle;
  final bool technical;
  final ValueChanged<bool> onTechnicalChanged;
  final String nonTechnicalLabel;
  final String technicalLabel;

  const LearnSectionHeader({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.technical,
    required this.onTechnicalChanged,
    required this.nonTechnicalLabel,
    required this.technicalLabel,
  });

  static const double _sideBySideMinWidth = 640;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _sideBySideMinWidth;

        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: AppThemes.primaryTextColor(context),
                ),
                SizedBox(width: context.spacing.sm),
                Flexible(
                  child: Text(
                    eyebrow,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppThemes.primaryTextColor(context),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: context.spacing.sm),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: wide ? 24 : 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                height: 1.25,
              ),
            ),
            SizedBox(height: context.spacing.sm),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                height: 1.5,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        );

        final tabs = ExplanationTabs(
          technical: technical,
          onChanged: onTechnicalChanged,
          nonTechnicalLabel: nonTechnicalLabel,
          technicalLabel: technicalLabel,
        );

        if (!wide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [titleBlock, SizedBox(height: 20), tabs],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: titleBlock),
            SizedBox(width: context.spacing.xl),
            SizedBox(width: 292, child: tabs),
          ],
        );
      },
    );
  }
}

/// A two-option switch shaped like the mockup's tab list: one recessed track,
/// the active level lifted onto its own surface.
class ExplanationTabs extends StatelessWidget {
  final bool technical;
  final ValueChanged<bool> onChanged;
  final String nonTechnicalLabel;
  final String technicalLabel;

  const ExplanationTabs({
    super.key,
    required this.technical,
    required this.onChanged,
    required this.nonTechnicalLabel,
    required this.technicalLabel,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;

    return Container(
      // 56dp track with 4dp inset leaves a 48dp tap target per tab.
      height: 56,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(context.radii.sm),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ExplanationTab(
              icon: Icons.lightbulb_outline,
              label: nonTechnicalLabel,
              selected: !technical,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _ExplanationTab(
              icon: Icons.code_rounded,
              label: technicalLabel,
              selected: technical,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExplanationTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ExplanationTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;
    final accent = AppThemes.primaryTextColor(context);

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? cs.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(context.radii.sm - 2),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(context.radii.sm - 2),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? accent : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? cs.onSurface : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
