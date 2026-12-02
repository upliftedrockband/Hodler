import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// Surface treatment of a dashboard promo card.
enum PromoCardTone {
  /// Tinted accent panel: the primary entry in the pair (the ledger).
  tinted,

  /// Glass panel: the supporting entry (insights), so the pair does not read
  /// as two identical orange tiles.
  glass,
}

/// A dashboard entry tile: accent icon plate, heading, one supporting line and
/// the action pinned to the bottom edge.
///
/// The two dashboard promos share this anatomy because they share one column
/// beside the yearly chart: the column decides their height, not each card's
/// copy, and the bottom-anchored action makes both cards close on their base
/// instead of leaving a hole under the shorter one.
class PromoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onTap;
  final PromoCardTone tone;

  static const double _radius = 16;
  static const double _padding = 20;
  static const double _plateSize = 32;

  const PromoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onTap,
    this.tone = PromoCardTone.glass,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colorScheme = theme.colorScheme;
    final accent = AppThemes.primaryTextColor(context);
    final isTinted = tone == PromoCardTone.tinted;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _plateSize,
              height: _plateSize,
              decoration: BoxDecoration(
                color: AppThemes.primary.withValues(
                  alpha: isTinted ? 0.22 : 0.14,
                ),
                borderRadius: BorderRadius.circular(context.radii.md),
                border: Border.all(
                  color: AppThemes.primary.withValues(
                    alpha: isTinted ? 0.45 : 0.3,
                  ),
                ),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            SizedBox(height: context.spacing.md),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                height: 1.45,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            // The minimum breathing room above the action; the column adds the
            // rest when the pair is stretched to the chart's height.
            SizedBox(height: context.spacing.md),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                actionLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left
                  : Icons.chevron_right,
              size: 16,
              color: accent,
            ),
          ],
        ),
      ],
    );

    final ink = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_radius),
      hoverColor: AppThemes.primary.withValues(alpha: 0.08),
      splashColor: AppThemes.primary.withValues(alpha: 0.12),
      highlightColor: AppThemes.primary.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: content,
      ),
    );

    final surface = isTinted
        ? Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppThemes.primary.withValues(alpha: 0.15),
                  AppThemes.primary.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(
                color: AppThemes.primary.withValues(alpha: 0.3),
              ),
            ),
            // The ink lives inside the surface so hover and splash paint over
            // the card's fill instead of behind it, where neither would show.
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(_radius),
              child: ink,
            ),
          )
        : GlassCard(
            borderRadius: _radius,
            padding: EdgeInsets.zero,
            child: Material(color: Colors.transparent, child: ink),
          );

    return surface;
  }
}
