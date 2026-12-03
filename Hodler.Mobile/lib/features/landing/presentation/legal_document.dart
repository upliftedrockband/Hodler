import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';

/// Building blocks shared by the landing page's long legal documents.
///
/// The privacy policy and the terms of use are two documents of the same
/// family, so they share one contents rail, one section rhythm and one link
/// style. Keeping the parts here means a change to the reading surface lands
/// on both pages at once and the two never drift apart visually.
class LegalContents extends StatelessWidget {
  const LegalContents({
    super.key,
    required this.label,
    required this.sections,
    required this.onJump,
  });

  final String label;
  final List<String> sections;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 14, bottom: 16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: LandingPalette.hairline),
          bottom: BorderSide(color: LandingPalette.hairline),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 2),
            child: Text(
              label.toUpperCase(),
              style: LandingText.label.copyWith(
                color: LandingPalette.text.withValues(alpha: 0.62),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < sections.length; i++)
                _ContentsChip(label: sections[i], onPressed: () => onJump(i)),
            ],
          ),
        ],
      ),
    );
  }
}

/// A contents entry. The hairline pill names the destination and keeps the
/// link legible at rest; it is not a card around content.
class _ContentsChip extends StatelessWidget {
  const _ContentsChip({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)
              ? LandingPalette.text
              : LandingPalette.text.withValues(alpha: 0.7),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.hovered)
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.transparent,
        ),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 13),
        ),
        side: const WidgetStatePropertyAll(
          BorderSide(color: LandingPalette.hairlineStrong),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: AppThemes.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
        ),
      ),
      child: Text(label),
    );
  }
}

class LegalSectionView extends StatelessWidget {
  const LegalSectionView({
    super.key,
    required this.title,
    required this.body,
    this.footer,
  });

  final String title;
  final String body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 38, bottom: 34),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: LandingPalette.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: AppThemes.fontFamily,
                fontSize: 21,
                fontWeight: FontWeight.w600,
                height: 1.24,
                letterSpacing: -0.2,
                color: LandingPalette.text,
              ),
            ),
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: _LegalBody(body),
          ),
          if (footer != null) ...[const SizedBox(height: 4), footer!],
        ],
      ),
    );
  }
}

/// Renders legal prose.
///
/// The ARB strings keep their structure as plain text: blank lines separate
/// paragraphs and lines starting with `- ` are list items. That keeps each
/// translation editable as one piece and lets the layout own the measure.
class _LegalBody extends StatelessWidget {
  const _LegalBody(this.body);

  final String body;

  @override
  Widget build(BuildContext context) {
    final style = LandingText.body(context).copyWith(
      fontSize: 15.5,
      height: 1.68,
      color: LandingPalette.text.withValues(alpha: 0.78),
    );

    final blocks = <Widget>[];
    for (final block in body.split('\n\n')) {
      final lines = block.split('\n');
      final isList = lines.every((line) => line.trimLeft().startsWith('- '));
      if (isList) {
        for (final line in lines) {
          blocks.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Bullet(text: line.trimLeft().substring(2), style: style),
            ),
          );
        }
      } else {
        blocks.add(Text(block, style: style));
      }
      blocks.add(const SizedBox(height: 16));
    }
    if (blocks.isNotEmpty) blocks.removeLast();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks,
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: LandingPalette.accent,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 13),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

/// A quiet inline link that aligns to the reading column's left edge.
///
/// It shares the 44px touch target of the landing's other text links but
/// drops their side padding so it can sit under a paragraph without an
/// artificial indent.
class LegalDocLink extends StatelessWidget {
  const LegalDocLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)
              ? LandingPalette.text
              : LandingPalette.muted,
        ),
        overlayColor: WidgetStatePropertyAll(
          Colors.white.withValues(alpha: 0.05),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: AppThemes.fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            height: 1.35,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label)),
          if (icon != null) ...[const SizedBox(width: 7), Icon(icon, size: 15)],
        ],
      ),
    );
  }
}
