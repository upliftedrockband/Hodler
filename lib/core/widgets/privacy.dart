import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The fixed mask shown in place of a sensitive figure while privacy mode is
/// on. The dot count is constant so the mask never leaks how many digits the
/// hidden value has.
const String privacyMask = '\u2022\u2022\u2022\u2022\u2022\u2022';

/// Renders [value], or [privacyMask] when [hidden].
///
/// The masked text takes the muted on-surface colour so it reads as withheld
/// rather than missing, and it is announced as "Values hidden" instead of as a
/// meaningless string of dots.
class PrivacyText extends StatelessWidget {
  final String value;
  final bool hidden;
  final TextStyle? style;
  final TextStyle? hiddenStyle;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextAlign? textAlign;
  final TextDirection? textDirection;

  const PrivacyText(
    this.value, {
    super.key,
    required this.hidden,
    this.style,
    this.hiddenStyle,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textAlign,
    this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final Widget text = Text(
      hidden ? privacyMask : value,
      style: hidden ? (hiddenStyle ?? style?.copyWith(color: muted)) : style,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textAlign: textAlign,
      textDirection: textDirection,
    );
    // Figures keep their own direction even inside an RTL page. The explicit
    // Directionality also protects the base direction on renderers that derive
    // it from the ambient widget tree.
    final Widget directed = textDirection == null
        ? text
        : Directionality(textDirection: textDirection!, child: text);

    if (!hidden) return directed;

    return Semantics(
      label: AppLocalizations.of(context)!.valuesHidden,
      child: ExcludeSemantics(child: directed),
    );
  }
}

/// Stands in for a chart body while privacy mode is on: the plot would expose
/// the portfolio's shape even without printed figures.
class PrivacyPlaceholder extends StatelessWidget {
  final double height;

  const PrivacyPlaceholder({super.key, this.height = 160});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              size: context.sizes.iconMd,
              color: cs.onSurfaceVariant,
            ),
            context.spacing.gapSm,
            Text(
              AppLocalizations.of(context)!.valuesHidden,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
