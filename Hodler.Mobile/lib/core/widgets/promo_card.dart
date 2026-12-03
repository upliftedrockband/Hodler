import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// Surface treatment of a dashboard promo card.
enum PromoCardTone {
  /// Tinted accent panel: a warm, brand-owned surface.
  tinted,

  /// Glass panel: the neutral surface, for a promo that must not compete with
  /// the accent.
  glass,
}

/// Anatomy of a dashboard promo card.
enum PromoCardLayout {
  /// Compact tile: icon on a tinted plate, a small heading, and the action in
  /// sentence case. Fits a narrow column beside the chart.
  plated,

  /// Wide band: a bare accent icon, a larger heading, a full sentence, and the
  /// action set in uppercase across the card's base. The Learn & Insights
  /// entry uses this so it reads as a destination rather than a second tile.
  band,
}

/// A dashboard entry tile: accent icon, heading, one supporting line and the
/// action pinned to the bottom edge.
///
/// The action is bottom-anchored so a card stretched by its row keeps its
/// action on the base instead of leaving a hole under the copy. Both cards lift
/// two pixels and warm their border on hover; the lift is skipped when the
/// system asks for reduced motion, because it is decoration, not feedback.
class PromoCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onTap;
  final PromoCardTone tone;
  final PromoCardLayout layout;

  static const double _platedRadius = 16;
  static const double _platedPadding = 20;
  static const double _plateSize = 32;

  const PromoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onTap,
    this.tone = PromoCardTone.glass,
    this.layout = PromoCardLayout.plated,
  });

  @override
  State<PromoCard> createState() => _PromoCardState();
}

class _PromoCardState extends State<PromoCard> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colorScheme = theme.colorScheme;
    final accent = AppThemes.primaryTextColor(context);
    final isTinted = widget.tone == PromoCardTone.tinted;
    final isBand = widget.layout == PromoCardLayout.band;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    // A hover lift is motion; the tint and border changes are not, so a reduced
    // motion request only drops the movement and keeps the response instant.
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final lifted = _hovered && !reduceMotion;

    final radius = isBand ? context.radii.lg : PromoCard._platedRadius;
    final padding = isBand
        ? context.spacing.xl + context.spacing.sm
        : PromoCard._platedPadding;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isBand)
              Icon(widget.icon, size: 28, color: accent)
            else
              Container(
                width: PromoCard._plateSize,
                height: PromoCard._plateSize,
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
                child: Icon(widget.icon, size: 18, color: accent),
              ),
            SizedBox(
              height: isBand
                  ? context.spacing.xl + context.spacing.lg
                  : context.spacing.md,
            ),
            Text(
              widget.title,
              style: isBand
                  ? theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      letterSpacing: -0.4,
                      color: colorScheme.onSurface,
                    )
                  : theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
            ),
            SizedBox(height: isBand ? context.spacing.sm : 4),
            Text(
              widget.body,
              style: isBand
                  ? theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      height: 1.55,
                      color: colorScheme.onSurfaceVariant,
                    )
                  : theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      height: 1.45,
                      color: colorScheme.onSurfaceVariant,
                    ),
            ),
            // The minimum breathing room above the action; the column adds the
            // rest when the card is stretched to its row's height. The band
            // keeps the generous gap the wide anatomy is drawn with.
            SizedBox(
              height: isBand ? context.spacing.xl * 3 : context.spacing.md,
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                isBand ? widget.actionLabel.toUpperCase() : widget.actionLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isBand ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: isBand ? 1.6 : 0.8,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedSlide(
              offset: lifted ? Offset(rtl ? -0.12 : 0.12, 0) : Offset.zero,
              duration: duration,
              curve: Curves.easeOutCubic,
              child: Icon(
                rtl ? Icons.chevron_left : Icons.chevron_right,
                size: isBand ? 18 : 16,
                color: accent,
              ),
            ),
          ],
        ),
      ],
    );

    final ink = InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(radius),
      // The tinted surface animates its own hover warmth, so an overlay on top
      // of it would double the effect. The glass surface has no animated fill,
      // so it keeps the ink response.
      hoverColor: isTinted
          ? Colors.transparent
          : AppThemes.primary.withValues(alpha: 0.08),
      focusColor: AppThemes.primary.withValues(alpha: 0.1),
      splashColor: AppThemes.primary.withValues(alpha: 0.12),
      highlightColor: AppThemes.primary.withValues(alpha: 0.05),
      child: Padding(padding: EdgeInsets.all(padding), child: content),
    );

    final surface = isTinted
        ? AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppThemes.primary.withValues(alpha: _hovered ? 0.21 : 0.15),
                  AppThemes.primary.withValues(alpha: _hovered ? 0.09 : 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: AppThemes.primary.withValues(
                  alpha: _hovered ? 0.55 : 0.35,
                ),
              ),
            ),
            // The ink lives inside the surface so splash paints over the card's
            // fill instead of behind it, where it would not show.
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              child: ink,
            ),
          )
        : AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: _hovered
                    ? AppThemes.primary.withValues(alpha: 0.45)
                    : Colors.transparent,
              ),
            ),
            child: GlassCard(
              borderRadius: radius,
              padding: EdgeInsets.zero,
              child: Material(color: Colors.transparent, child: ink),
            ),
          );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        transform: lifted ? Matrix4.translationValues(0, -2, 0) : null,
        child: surface,
      ),
    );
  }
}
