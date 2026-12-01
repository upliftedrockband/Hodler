import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The dashboard's entry point to the insights page.
///
/// It sits below the connected sources as a full-width band rather than as a
/// second orange promo tile: the ledger card already owns the tinted format, so
/// this one keeps the glass surface and lets the accent sit in the icon plate
/// and the border. Tapping anywhere opens the page, exactly like the ledger
/// card does for transactions.
class InsightsPromoCard extends StatelessWidget {
  final VoidCallback onTap;

  /// Width at which the action sits on the text's row instead of under it.
  static const double _inlineActionMinWidth = 520;

  const InsightsPromoCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final accent = AppThemes.primaryTextColor(context);

    final action = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.insightsPromoAction,
          style: theme.textTheme.labelMedium?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: accent,
          ),
        ),
        const SizedBox(width: 4),
        Icon(
          Directionality.of(context) == TextDirection.rtl
              ? Icons.chevron_left
              : Icons.chevron_right,
          size: 18,
          color: accent,
        ),
      ],
    );

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(context.radii.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radii.lg),
        hoverColor: AppThemes.primary.withValues(alpha: 0.06),
        splashColor: AppThemes.primary.withValues(alpha: 0.12),
        highlightColor: AppThemes.primary.withValues(alpha: 0.05),
        child: GlassCard(
          borderRadius: context.radii.lg,
          padding: EdgeInsets.all(context.spacing.xl),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final inlineAction =
                  constraints.maxWidth >= _inlineActionMinWidth;

              final heading = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppThemes.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(context.radii.md),
                      border: Border.all(
                        color: AppThemes.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Icon(
                      Icons.menu_book_outlined,
                      size: 22,
                      color: accent,
                    ),
                  ),
                  SizedBox(width: context.spacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.insightsPromoTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.insightsPromoBody,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            height: 1.45,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (inlineAction) ...[
                    const SizedBox(width: 16),
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: action,
                    ),
                  ],
                ],
              );

              if (inlineAction) return heading;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heading,
                  const SizedBox(height: 16),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: 44 + context.spacing.lg,
                    ),
                    child: action,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
