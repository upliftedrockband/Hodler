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

  /// Optional control or status that belongs on the title row, such as the
  /// sentiment band chip. Without one the header is just the icon and title.
  final Widget? trailing;

  const InsightsCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.description,
    this.trailing,
  });

  /// The inset every insights card applies. A card that works out its own
  /// content width for a shared row subtracts the same number.
  static EdgeInsets paddingFor(BuildContext context) =>
      EdgeInsets.all(context.spacing.xl);

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    // A card that shares its row is stretched to the taller card's height; its
    // content then gets the remaining space so it can divide it instead of
    // leaving a hole at the card's base. A stacked card keeps its natural
    // height, because there is no height to fill.
    final stretched = InsightsCardSlot.isStretchedOf(context);

    return GlassCard(
      padding: paddingFor(context),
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
              if (trailing != null) ...[
                SizedBox(width: context.spacing.sm),
                trailing!,
              ],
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
          if (stretched) Expanded(child: child) else child,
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

/// Two cards side by side once the page is wide enough, stacked below that.
///
/// Both cards share one row height, so their bottom edges line up instead of
/// leaving a hole under the shorter one. [IntrinsicHeight] measures the taller
/// card and stretches the other to it, which keeps the content at its natural
/// height above the card's own padding.
///
/// The row knows the width of each slot, so it hands that number to the cards
/// ([InsightsCardSlot]) instead of letting them measure themselves: a
/// [LayoutBuilder] cannot answer the intrinsic-height query above, and a card
/// that measured itself would break the row it sits in.
class InsightsCardRow extends StatelessWidget {
  final List<Widget> children;

  /// Width at which the cards sit side by side.
  static const double minWidth = 880;

  const InsightsCardRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = context.spacing.lg;

        if (constraints.maxWidth < minWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                InsightsCardSlot(
                  width: constraints.maxWidth,
                  stretched: false,
                  child: children[i],
                ),
              ],
            ],
          );
        }

        // The gaps take their share first; what is left is split evenly, so a
        // row of two cards gives each the same cell.
        final slotWidth =
            (constraints.maxWidth - gap * (children.length - 1)) /
            children.length;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(
                  child: InsightsCardSlot(
                    width: slotWidth,
                    stretched: true,
                    child: children[i],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// The width a card occupies inside an [InsightsCardRow], padding included.
///
/// The row already resolved the geometry, so the card reads the number from
/// here rather than measuring the same box a second time.
class InsightsCardSlot extends InheritedWidget {
  final double width;

  /// True when the cards share one row height. The card then has a bounded
  /// height to fill, which lets its content divide that height instead of
  /// piling its figures at the top and leaving the rest of the glass empty.
  final bool stretched;

  const InsightsCardSlot({
    super.key,
    required this.width,
    required this.stretched,
    required super.child,
  });

  static double? widthOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InsightsCardSlot>()?.width;

  static bool isStretchedOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<InsightsCardSlot>()
          ?.stretched ??
      false;

  @override
  bool updateShouldNotify(InsightsCardSlot oldWidget) =>
      oldWidget.width != width || oldWidget.stretched != stretched;
}

/// Builds a card's content with the width it actually has to fill.
///
/// Inside an [InsightsCardRow] that width comes from the slot the row measured,
/// [padding] removed. Anywhere else the card measures itself with a
/// [LayoutBuilder], which is safe because no row is asking it for intrinsic
/// dimensions in that case.
class InsightsCardContent extends StatelessWidget {
  /// The card's own padding. It is subtracted from the slot width because the
  /// slot spans the whole card, padding included.
  final EdgeInsetsGeometry padding;

  final Widget Function(BuildContext context, double width) builder;

  const InsightsCardContent({
    super.key,
    required this.padding,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final slotWidth = InsightsCardSlot.widthOf(context);
    if (slotWidth != null) {
      final inset = padding.resolve(Directionality.of(context)).horizontal;
      return builder(context, slotWidth > inset ? slotWidth - inset : 0);
    }

    return LayoutBuilder(
      builder: (context, constraints) => builder(context, constraints.maxWidth),
    );
  }
}
