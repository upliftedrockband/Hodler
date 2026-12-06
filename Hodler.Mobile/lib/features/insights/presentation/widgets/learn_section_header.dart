import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// The header both learning sections share: a brand eyebrow, the section
/// title, a line of provenance, and the non-technical / technical switch.
///
/// The title block is the section's disclosure control: tapping it folds the
/// reading body away and the chevron turns to say which state is next. The
/// switch only appears while the section is open, because a level the reader
/// cannot see yet has nothing to switch.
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
  final bool expanded;
  final VoidCallback onToggle;
  final String expandLabel;
  final String collapseLabel;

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
    required this.expanded,
    required this.onToggle,
    required this.expandLabel,
    required this.collapseLabel,
  });

  static const double _sideBySideMinWidth = 640;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final toggleDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _sideBySideMinWidth;

        final titleBlock = Semantics(
          button: true,
          expanded: expanded,
          hint: expanded ? collapseLabel : expandLabel,
          child: Tooltip(
            message: expanded ? collapseLabel : expandLabel,
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(context.radii.md),
              splashColor: AppThemes.primary.withValues(alpha: 0.08),
              highlightColor: AppThemes.primary.withValues(alpha: 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        icon,
                        size: 16,
                        color: AppThemes.primaryTextColor(context),
                      ),
                      SizedBox(width: context.spacing.sm),
                      Expanded(
                        child: Text(
                          eyebrow,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppThemes.primaryTextColor(context),
                          ),
                        ),
                      ),
                      SizedBox(width: context.spacing.sm),
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0,
                        duration: toggleDuration,
                        curve: Curves.easeOutCubic,
                        child: Icon(
                          Icons.expand_more,
                          size: 22,
                          color: expanded
                              ? AppThemes.primaryTextColor(context)
                              : cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.spacing.sm),
                  Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: wide ? 24 : 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: context.spacing.sm),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      height: 1.5,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
            children: [
              titleBlock,
              if (expanded) ...[SizedBox(height: 20), tabs],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: titleBlock),
            if (expanded) ...[
              SizedBox(width: context.spacing.xl),
              SizedBox(width: 292, child: tabs),
            ],
          ],
        );
      },
    );
  }
}

/// The foldable body under a [LearnSectionHeader].
///
/// The body is only built while open, so a collapsed section does not keep its
/// diagrams in the semantics tree or pay to lay them out. The size transition
/// is dropped under reduce motion.
class LearnSectionBody extends StatelessWidget {
  final bool expanded;
  final Widget child;

  const LearnSectionBody({
    super.key,
    required this.expanded,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return ClipRect(
      child: AnimatedSize(
        duration: duration,
        curve: Curves.easeOutCubic,
        alignment: AlignmentDirectional.topStart,
        child: expanded
            ? Padding(
                padding: EdgeInsetsDirectional.only(top: context.spacing.xl),
                child: child,
              )
            : const SizedBox(width: double.infinity, height: 0),
      ),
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
    final radius = context.radii.md;

    return Container(
      // 58dp track: the 4dp inset and the 1dp border on each side are both
      // subtracted from the child, leaving the 48dp tap target per tab.
      height: 58,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        // The track is a recess: a barely-there ink tint, closed by a hairline
        // rather than the bright outline a raw `withValues` would draw.
        color: AppThemes.raised(context, 0.04),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppThemes.hairline(context, 0.7)),
      ),
      child: Row(
        // Stretch, not centre: the two levels must fill the 48dp inside the
        // track. Left loose, each plate collapsed to its text height and read
        // as a thin lozenge floating in the middle of the recess.
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
    final radius = BorderRadius.circular(context.radii.md - 4);
    final dark = theme.brightness == Brightness.dark;

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        // The selected level is a plate lifted off the recessed track, not a
        // hole cut into it: a soft paper tint in dark, a white card in light.
        decoration: BoxDecoration(
          color: selected
              ? (dark
                    ? Colors.white.withValues(alpha: 0.1)
                    : AppThemes.surfaceLight)
              : Colors.transparent,
          borderRadius: radius,
          border: Border.all(
            // 4% track vs 10% plate is a 6-point step; the edge adds the
            // rest so the selected level reads as lifted, not as a tint.
            color: selected
                ? (dark
                      ? Colors.white.withValues(alpha: 0.14)
                      : AppThemes.hairline(context))
                : Colors.transparent,
          ),
          boxShadow: selected && !dark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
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
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: selected ? cs.onSurface : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
