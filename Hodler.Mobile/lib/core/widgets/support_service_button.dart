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
