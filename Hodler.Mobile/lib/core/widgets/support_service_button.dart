import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';

/// A provider-branded tip button, drawn in Flutter rather than embedded as the
/// services' scripts or remote assets. The public landing page and the settings
/// community section use the same two buttons, so the destination and its brand
/// read identically in both places.
///
/// Both brands use a light fill, so the label and the mark stay black: white on
/// Ko-fi blue measures 2.5:1. The fills are brand colours, not accents, and must
/// not be reused for anything else.
class SupportServiceButton extends StatelessWidget {
  /// Buy Me a Coffee, in the provider's `#FFDD00`.
  const SupportServiceButton.coffee({
    super.key,
    required this.label,
    this.onPressed,
  }) : mark = 'assets/images/support/buymeacoffee.png',
       background = coffeeBackground;

  /// Ko-fi, in the provider's `#72A4F2`.
  const SupportServiceButton.kofi({
    super.key,
    required this.label,
    this.onPressed,
  }) : mark = 'assets/images/support/kofi.png',
       background = kofiBackground;

  static const Color coffeeBackground = Color(0xFFFFDD00);
  static const Color kofiBackground = Color(0xFF72A4F2);

  /// Black on both fills; never the theme's `onPrimary`.
  static const Color ink = AppThemes.onAccent;

  final String label;
  final String mark;
  final Color background;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsetsDirectional.only(start: 16, end: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        overlayColor: Colors.black.withValues(alpha: 0.08),
        textStyle: const TextStyle(
          fontFamily: AppThemes.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      // The mark, the label and the open-in-new glyph stay one cluster and
      // centre together, so a full-width button never looks like two detached
      // icons with a floating word between them.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            mark,
            width: 19,
            height: 19,
            excludeFromSemantics: true,
            filterQuality: FilterQuality.high,
          ),
          const SizedBox(width: 9),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          const SizedBox(width: 8),
          const Icon(Icons.open_in_new, size: 14),
        ],
      ),
    );
  }
}

/// The coffee and Ko-fi buttons as one responsive pair that fills its parent.
///
/// The two tip actions share the card's width instead of sitting at their own
/// measure with dead space beside them: equal halves while both labels fit on
/// one line, stacked full-width once the container is too narrow for that.
/// The landing's support panel and the settings community card both use it, so
/// the pair breaks at the same place on either surface.
///
/// Callers pass [stacked] from the width they already measure. The pair cannot
/// decide it with a [LayoutBuilder] because the settings card sits inside an
/// [IntrinsicHeight] row, and a layout builder has no intrinsic height to
/// report there.
class SupportServiceButtons extends StatelessWidget {
  const SupportServiceButtons({
    super.key,
    required this.coffee,
    required this.kofi,
    required this.stacked,
  });

  /// Below this container width the labels stop fitting side by side and the
  /// pair stacks. It accommodates the longest shipped translation ("Unterstütze
  /// mich auf Ko-fi" and the Farsi label) on one line.
  static const double sideBySideMinWidth = 560;

  /// Whether a container of [availableWidth] is too narrow for one line.
  static bool stacksAt(double availableWidth) =>
      availableWidth < sideBySideMinWidth;

  final SupportServiceButton coffee;
  final SupportServiceButton kofi;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    if (!stacked) {
      return Row(
        children: [
          Expanded(child: coffee),
          const SizedBox(width: 12),
          Expanded(child: kofi),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [coffee, const SizedBox(height: 12), kofi],
    );
  }
}
