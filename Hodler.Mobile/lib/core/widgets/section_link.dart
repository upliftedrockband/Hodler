import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// A plain text navigation action that sits at the end of a section header,
/// such as "See all" above the connected wallets.
///
/// It is deliberately chrome-free: no fill, no border and no minimum height, so
/// it never makes a header taller than one without an action (the two connected
/// source headers share a row on wide layouts). The label keeps the accent
/// colour and a chevron that mirrors in RTL; hover underlines the label instead
/// of painting a background.
class SectionLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const SectionLink({super.key, required this.label, required this.onTap});

  @override
  State<SectionLink> createState() => _SectionLinkState();
}

class _SectionLinkState extends State<SectionLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = AppThemes.primaryTextColor(context);
    final labelStyle = context.theme.textTheme.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: accent,
      decoration: _hovered ? TextDecoration.underline : TextDecoration.none,
      decorationColor: accent,
      decorationThickness: 1.2,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: TextButton(
        onPressed: widget.onTap,
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(accent),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return accent.withValues(alpha: 0.10);
            }
            if (states.contains(WidgetState.focused)) {
              return accent.withValues(alpha: 0.12);
            }
            return Colors.transparent;
          }),
          minimumSize: const WidgetStatePropertyAll(Size.zero),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 4),
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.radii.sm),
            ),
          ),
          animationDuration: const Duration(milliseconds: 120),
          textStyle: WidgetStatePropertyAll(labelStyle),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.label, style: labelStyle),
            const SizedBox(width: 2),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left
                  : Icons.chevron_right,
              size: 16,
              color: accent,
            ),
          ],
        ),
      ),
    );
  }
}
