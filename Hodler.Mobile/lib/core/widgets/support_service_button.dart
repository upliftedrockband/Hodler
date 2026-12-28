import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';

/// A provider-branded support button, drawn in Flutter rather than embedded as
/// the services' scripts or remote assets. The public landing page and the
/// settings community section use the same buttons, so the destinations and
/// their brands read identically in both places.
///
/// The tip brands use a light fill, so their label and mark stay black: white
/// on Ko-fi blue measures 2.5:1. The Bitcoin button uses the bitcoin.org word
/// mark, whose lettering is white, so it takes the publisher's dark green
/// instead. None of these fills are accents and none may be reused for
/// anything else.
class SupportServiceButton extends StatelessWidget {
  /// Buy Me a Coffee, in the provider's `#FFDD00`.
  const SupportServiceButton.coffee({
    super.key,
    required this.label,
    this.onPressed,
  }) : mark = 'assets/images/support/buymeacoffee.png',
       background = coffeeBackground,
       foreground = AppThemes.onAccent,
       markWidth = 19,
       markHeight = 19,
       markTrailing = false,
       showOpenInNew = true,
       tooltip = null;

  /// Ko-fi, in the provider's `#72A4F2`.
  const SupportServiceButton.kofi({
    super.key,
    required this.label,
    this.onPressed,
  }) : mark = 'assets/images/support/kofi.png',
       background = kofiBackground,
       foreground = AppThemes.onAccent,
       markWidth = 19,
       markHeight = 19,
       markTrailing = false,
       showOpenInNew = true,
       tooltip = null;

  /// Patreon, in the provider's `#FF424D`.
  const SupportServiceButton.patreon({
    super.key,
    required this.label,
    this.onPressed,
  }) : mark = 'assets/images/support/patreon.png',
       background = patreonBackground,
       foreground = AppThemes.onAccent,
       markWidth = 19,
       markHeight = 19,
       markTrailing = false,
       showOpenInNew = true,
       tooltip = null;

  /// Bitcoin, on bitcoin.org's dark green. The bundled mark is the publisher's
  /// "bitcoin" word mark (orange coin plus white lettering), so it follows the
  /// label instead of leading it and the label itself is just "Donate".
  const SupportServiceButton.bitcoin({
    super.key,
    required this.label,
    this.onPressed,
    this.tooltip,
  }) : mark = 'assets/images/support/bitcoin.png',
       background = bitcoinBackground,
       foreground = Colors.white,
       markWidth = 84,
       markHeight = 18,
       markTrailing = true,
       showOpenInNew = false;

  static const Color coffeeBackground = Color(0xFFFFDD00);
  static const Color kofiBackground = Color(0xFF72A4F2);
  static const Color patreonBackground = Color(0xFFFF424D);
  static const Color bitcoinBackground = Color(0xFF17402F);

  /// Black on the two light fills; never the theme's `onPrimary`.
  static const Color ink = AppThemes.onAccent;

  final String label;
  final String mark;
  final Color background;
  final Color foreground;
  final double markWidth;
  final double markHeight;
  final bool markTrailing;
  final bool showOpenInNew;

  /// The full action name when the visible label is only part of it, e.g.
  /// "Donate" followed by the "bitcoin" word mark.
  final String? tooltip;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final markImage = Image.asset(
      mark,
      width: markWidth,
      height: markHeight,
      excludeFromSemantics: true,
      filterQuality: FilterQuality.high,
    );
    final text = Flexible(child: Text(label, textAlign: TextAlign.center));

    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        elevation: 0,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsetsDirectional.only(start: 16, end: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        overlayColor: (foreground == Colors.white
                ? Colors.white
                : Colors.black)
            .withValues(alpha: 0.08),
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
          if (!markTrailing) ...[markImage, const SizedBox(width: 9)],
          text,
          if (markTrailing) ...[const SizedBox(width: 9), markImage],
          if (showOpenInNew) ...[
            const SizedBox(width: 8),
            const Icon(Icons.open_in_new, size: 14),
          ],
        ],
      ),
    );

    final description = tooltip;
    if (description == null) return button;
    return Tooltip(message: description, child: button);
  }
}

/// The support buttons as one responsive group that fills its parent.
///
/// Equal columns while every label fits on one line, stacked full-width once
/// the container is too narrow for that. The landing's support panel and the
/// settings community card both use it, so the group breaks at the same place
/// on either surface.
///
/// Callers pass [stacked] from the width they already measure. The group cannot
/// decide it with a [LayoutBuilder] because the settings card sits inside an
/// [IntrinsicHeight] row, and a layout builder has no intrinsic height to
/// report there.
class SupportServiceButtons extends StatelessWidget {
  const SupportServiceButtons({
    super.key,
    required this.coffee,
    required this.kofi,
    required this.patreon,
    required this.bitcoin,
    required this.stacked,
  });

  /// Below this container width the buttons stop fitting in two columns and
  /// stack in one. It leaves each column wide enough for the longest shipped
  /// translation ("Unterstütze mich auf Ko-fi" and the Farsi label) on one line.
  static const double sideBySideMinWidth = 660;

  /// Whether a container of [availableWidth] is too narrow for two columns.
  static bool stacksAt(double availableWidth) =>
      availableWidth < sideBySideMinWidth;

  final SupportServiceButton coffee;
  final SupportServiceButton kofi;
  final SupportServiceButton patreon;
  final SupportServiceButton bitcoin;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    if (!stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: coffee),
              const SizedBox(width: 12),
              Expanded(child: kofi),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: patreon),
              const SizedBox(width: 12),
              Expanded(child: bitcoin),
            ],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        coffee,
        const SizedBox(height: 12),
        kofi,
        const SizedBox(height: 12),
        patreon,
        const SizedBox(height: 12),
        bitcoin,
      ],
    );
  }
}
