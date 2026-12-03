import 'package:flutter/material.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/landing/presentation/impressum_page.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/features/landing/presentation/legal_page_frame.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The public GDPR privacy policy of the landing page.
///
/// It is a Read surface: the visitor has to find a specific answer, so the
/// document opens with a contents rail, states the controller and the
/// incomplete operator details before any prose, and then walks the GDPR
/// points in the order a reader expects: what is processed, why, who receives
/// it, how long it stays, and which rights exist.
///
/// The text lives in the ARB files. Keeping one source per locale means the
/// German Datenschutzerklärung can be proof-read as prose instead of being
/// assembled from fragments at runtime.
class LandingPrivacyPolicyPage extends StatefulWidget {
  const LandingPrivacyPolicyPage({super.key});

  @override
  State<LandingPrivacyPolicyPage> createState() =>
      _LandingPrivacyPolicyPageState();
}

class _LandingPrivacyPolicyPageState extends State<LandingPrivacyPolicyPage> {
  final _scrollController = ScrollController();

  /// One anchor per section, created on first use. Keeping them in a map means
  /// adding or removing a section can never desynchronise the contents rail
  /// from the document's keys.
  final Map<int, GlobalKey> _sectionKeys = {};

  GlobalKey _keyFor(int index) =>
      _sectionKeys.putIfAbsent(index, GlobalKey.new);

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    Scrollable.ensureVisible(
      target,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 520),
      curve: Curves.easeInOutCubic,
      alignment: 0.04,
    );
  }

  void _scrollToTop() {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _scrollController.jumpTo(0);
      return;
    }
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final sections = <_PolicySection>[
      _PolicySection(l10n.privacyDocScopeTitle, l10n.privacyDocScopeBody),
      _PolicySection(l10n.privacyDocWebsiteTitle, l10n.privacyDocWebsiteBody),
      _PolicySection(l10n.privacyDocStorageTitle, l10n.privacyDocStorageBody),
      _PolicySection(l10n.privacyDocAccountTitle, l10n.privacyDocAccountBody),
      _PolicySection(
        l10n.privacyDocPortfolioTitle,
        l10n.privacyDocPortfolioBody,
      ),
      _PolicySection(
        l10n.privacyDocRecipientsTitle,
        l10n.privacyDocRecipientsBody,
      ),
      _PolicySection(
        l10n.privacyDocTransfersTitle,
        l10n.privacyDocTransfersBody,
      ),
      _PolicySection(
        l10n.privacyDocRetentionTitle,
        l10n.privacyDocRetentionBody,
      ),
      _PolicySection(l10n.privacyDocSecurityTitle, l10n.privacyDocSecurityBody),
      _PolicySection(l10n.privacyDocRightsTitle, l10n.privacyDocRightsBody),
      _PolicySection(l10n.privacyDocObjectTitle, l10n.privacyDocObjectBody),
      _PolicySection(
        l10n.privacyDocAutomatedTitle,
        l10n.privacyDocAutomatedBody,
      ),
      _PolicySection(
        l10n.privacyDocProvisionTitle,
        l10n.privacyDocProvisionBody,
      ),
      _PolicySection(l10n.privacyDocChangesTitle, l10n.privacyDocChangesBody),
      _PolicySection(l10n.privacyDocContactTitle, l10n.privacyDocContactBody),
    ];

    return LegalPageFrame(
      title: l10n.privacyDocTitle,
      meta: l10n.privacyDocLastUpdated,
      intro: l10n.privacyDocIntro,
      scrollController: _scrollController,
      children: [
        LegalFactRow(
          label: l10n.impressumOperatorLabel,
          value: l10n.impressumOperatorPlaceholder,
        ),
        LegalFactRow(
          label: l10n.impressumAddressLabel,
          value: l10n.impressumAddressPlaceholder,
        ),
        LegalFactRow(
          label: l10n.impressumContactLabel,
          value: l10n.impressumContactPlaceholder,
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.info_outline,
                size: 17,
                color: LandingPalette.accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.privacyDocIncompleteNote,
                style: LandingText.small.copyWith(
                  fontSize: 13,
                  height: 1.55,
                  color: LandingPalette.text.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _DocLink(
            label: l10n.landingFooterImpressum,
            icon: Icons.arrow_forward,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ImpressumPage()),
            ),
          ),
        ),
        const SizedBox(height: 30),
        if (!LandingLayout.of(context).compact) ...[
          _Contents(
            label: l10n.privacyDocContents,
            onJump: (index) => _scrollTo(_keyFor(index)),
            sections: [for (final section in sections) section.title],
          ),
        ],
        for (var i = 0; i < sections.length; i++)
          _PolicySectionView(
            key: _keyFor(i),
            title: sections[i].title,
            body: sections[i].body,
            footer: i == sections.length - 1
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _DocLink(
                      label: l10n.openIssueOnGithub,
                      icon: Icons.open_in_new,
                      onPressed: () =>
                          openExternalLink(context, AppLinks.githubIssues),
                    ),
                  )
                : null,
          ),
        const SizedBox(height: 28),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _DocLink(
            label: l10n.privacyDocBackToTop,
            icon: Icons.arrow_upward,
            onPressed: _scrollToTop,
          ),
        ),
      ],
    );
  }
}

class _PolicySection {
  const _PolicySection(this.title, this.body);

  final String title;
  final String body;
}

class _Contents extends StatelessWidget {
  const _Contents({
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

class _PolicySectionView extends StatelessWidget {
  const _PolicySectionView({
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
            child: _PolicyBody(body),
          ),
          if (footer != null) ...[const SizedBox(height: 4), footer!],
        ],
      ),
    );
  }
}

/// Renders the policy prose.
///
/// The ARB strings keep their structure as plain text: blank lines separate
/// paragraphs and lines starting with `- ` are list items. That keeps each
/// translation editable as one piece and lets the layout own the measure.
class _PolicyBody extends StatelessWidget {
  const _PolicyBody(this.body);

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
class _DocLink extends StatelessWidget {
  const _DocLink({required this.label, required this.onPressed, this.icon});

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
