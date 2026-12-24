import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/models/supported_locale.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/flag_icon.dart';
import 'package:hodler/core/widgets/hodler_logo.dart';
import 'package:hodler/features/landing/presentation/landing_distribution.dart';
import 'package:hodler/features/landing/presentation/landing_hero_3d.dart';
import 'package:hodler/features/landing/presentation/landing_reveal.dart';
import 'package:hodler/features/landing/presentation/landing_sections.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Public landing page for Hodler.
///
/// Served at `/home` on web and shown by [AppWrapper] as the start screen for
/// visitors without a session. It is a Persuade surface: its job is to make the
/// offer legible, show the product at work, and lead into the app. The visual
/// world is the app's own dark glass system, not a separate marketing theme.
///
/// The same page is also published on its own as the static promotion site
/// (`lib/main_site.dart`). That build has no app behind it, so it passes a
/// null [onOpenApp]: every "Open Hodler" action becomes "Get Hodler" and
/// scrolls to the distribution section instead of leaving for a login.
class LandingPage extends StatefulWidget {
  const LandingPage({
    super.key,
    required this.onOpenApp,
    required this.onLocaleSelected,
  });

  /// Leaves the landing for the app. Null on the static site.
  final VoidCallback? onOpenApp;
  final ValueChanged<String> onLocaleSelected;

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _scrollController = ScrollController();
  final _productKey = GlobalKey();
  final _integrationsKey = GlobalKey();
  final _privacyKey = GlobalKey();
  final _getKey = GlobalKey();
  final _faqKey = GlobalKey();
  final _faqSectionKey = GlobalKey<FaqSectionState>();

  bool _valuesHidden = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleHidden() => setState(() => _valuesHidden = !_valuesHidden);

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    Scrollable.ensureVisible(
      target,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 620),
      curve: Curves.easeInOutCubic,
      alignment: 0.02,
    );
  }

  /// Opens the connection answer first and scrolls to it, so the integrations
  /// link lands on an explanation instead of leaving the page.
  void _showConnections() {
    _faqSectionKey.currentState?.open(FaqSection.connectionsIndex);
    _scrollTo(_faqKey);
  }

  /// The page's primary action: open the app when there is one behind the
  /// page, otherwise lead to the ways of getting Hodler.
  LandingPrimaryAction _primaryAction(AppLocalizations l10n) {
    final openApp = widget.onOpenApp;
    if (openApp != null) {
      return LandingPrimaryAction(
        label: l10n.landingOpenApp,
        shortLabel: l10n.landingOpenAppShort,
        icon: Icons.arrow_forward,
        onPressed: openApp,
      );
    }
    return LandingPrimaryAction(
      label: l10n.landingGetCta,
      shortLabel: l10n.landingGetCta,
      icon: Icons.arrow_downward,
      onPressed: () => _scrollTo(_getKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primary = _primaryAction(l10n);

    Widget reveal(Widget child) =>
        LandingReveal(controller: _scrollController, child: child);

    return Theme(
      data: AppThemes.darkTheme.copyWith(
        scaffoldBackgroundColor: LandingPalette.bg,
      ),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: LandingPalette.bg,
          body: SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  _LandingNav(
                    primary: primary,
                    onLocaleSelected: widget.onLocaleSelected,
                    destinations: [
                      _NavDestination(
                        label: l10n.landingNavProduct,
                        onTap: () => _scrollTo(_productKey),
                      ),
                      _NavDestination(
                        label: l10n.landingNavIntegrations,
                        onTap: () => _scrollTo(_integrationsKey),
                      ),
                      _NavDestination(
                        label: l10n.landingNavPrivacy,
                        onTap: () => _scrollTo(_privacyKey),
                      ),
                      _NavDestination(
                        label: l10n.landingNavFaq,
                        onTap: () => _scrollTo(_faqKey),
                      ),
                    ],
                  ),
                  LandingHero(
                    primary: primary,
                    scrollController: _scrollController,
                  ),
                  reveal(
                    LandingSection(
                      key: _integrationsKey,
                      band: true,
                      bottomHairline: true,
                      child: IntegrationsSection(
                        onShowConnections: _showConnections,
                      ),
                    ),
                  ),
                  reveal(
                    LandingSection(
                      key: _productKey,
                      child: FeaturesSection(
                        hidden: _valuesHidden,
                        onToggleHidden: _toggleHidden,
                        controller: _scrollController,
                      ),
                    ),
                  ),
                  reveal(
                    LandingSection(
                      key: _privacyKey,
                      band: true,
                      child: PrivacySection(onOpenApp: widget.onOpenApp),
                    ),
                  ),
                  reveal(
                    LandingSection(
                      key: _getKey,
                      child: const DistributionSection(),
                    ),
                  ),
                  reveal(
                    LandingSection(
                      topHairline: true,
                      child: LanguagesSection(
                        onLocaleSelected: widget.onLocaleSelected,
                      ),
                    ),
                  ),
                  reveal(
                    LandingSection(
                      key: _faqKey,
                      topHairline: true,
                      child: FaqSection(key: _faqSectionKey),
                    ),
                  ),
                  reveal(
                    LandingSection(
                      band: true,
                      topHairline: true,
                      child: const GithubSection(),
                    ),
                  ),
                  reveal(
                    LandingSection(
                      verticalPadding:
                          LandingLayout.of(context).sectionGap * 1.1,
                      child: FinalCtaSection(
                        action: primary,
                        body: widget.onOpenApp == null
                            ? l10n.landingSiteFinalBody
                            : l10n.landingFinalBody,
                        label: widget.onOpenApp == null
                            ? l10n.landingGetCta
                            : l10n.landingFinalCta,
                      ),
                    ),
                  ),
                  reveal(
                    LandingSection(
                      verticalPadding: 34,
                      topHairline: true,
                      child: const FooterSection(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;
}

class _LandingNav extends StatelessWidget {
  const _LandingNav({
    required this.destinations,
    required this.primary,
    required this.onLocaleSelected,
  });

  final List<_NavDestination> destinations;
  final LandingPrimaryAction primary;
  final ValueChanged<String> onLocaleSelected;

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: LandingPalette.bg,
        border: Border(bottom: BorderSide(color: LandingPalette.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: layout.gutter,
          vertical: layout.compact ? 10 : 14,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: layout.contentMax),
            child: Row(
              children: [
                HodlerLogoLockup(height: layout.compact ? 27 : 30),
                if (layout.wide) ...[
                  const SizedBox(width: 28),
                  for (final destination in destinations)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 2),
                      child: LandingTextLink(
                        label: destination.label,
                        onPressed: destination.onTap,
                      ),
                    ),
                ],
                const Spacer(),
                // The locale menu yields before the primary action does: under
                // 420 the open-app button and the wordmark need the whole
                // line, and the language band further down still offers every
                // locale.
                if (!layout.compact || layout.width >= 420) ...[
                  _LanguageMenu(
                    onLocaleSelected: onLocaleSelected,
                    compact: layout.compact,
                  ),
                  const SizedBox(width: 10),
                ],
                LandingButton(
                  label: layout.compact ? primary.shortLabel : primary.label,
                  icon: primary.icon,
                  onPressed: primary.onPressed,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({required this.onLocaleSelected, this.compact = false});

  final ValueChanged<String> onLocaleSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentCode = Localizations.localeOf(context).languageCode;
    final current =
        SupportedLocale.fromCode(currentCode) ?? SupportedLocale.defaultLocale;

    return PopupMenuButton<String>(
      onSelected: onLocaleSelected,
      tooltip: l10n.language,
      color: LandingPalette.raised,
      elevation: 8,
      offset: const Offset(0, 46),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: LandingPalette.hairlineStrong),
      ),
      itemBuilder: (context) => [
        for (final locale in SupportedLocale.values)
          PopupMenuItem<String>(
            value: locale.code,
            child: Row(
              children: [
                FlagIcon(countryCode: locale.flag, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    locale.nativeName,
                    style: TextStyle(
                      fontFamily: AppThemes.fontFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: LandingPalette.text,
                    ),
                  ),
                ),
                if (locale.code == current.code)
                  const Icon(
                    Icons.check,
                    size: 16,
                    color: LandingPalette.accent,
                  ),
              ],
            ),
          ),
      ],
      child: Container(
        width: compact ? 44 : null,
        height: 44,
        padding: compact
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: LandingPalette.hairlineStrong),
        ),
        child: compact
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FlagIcon(countryCode: current.flag, size: 18),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.expand_more,
                    size: 12,
                    color: LandingPalette.muted,
                  ),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FlagIcon(countryCode: current.flag, size: 17),
                  const SizedBox(width: 8),
                  Text(
                    current.code.toUpperCase(),
                    style: LandingText.mono(
                      11.5,
                      color: LandingPalette.text,
                      weight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.expand_more,
                    size: 15,
                    color: LandingPalette.muted,
                  ),
                ],
              ),
      ),
    );
  }
}

class LandingHero extends StatelessWidget {
  const LandingHero({
    super.key,
    required this.primary,
    this.scrollController,
  });

  final LandingPrimaryAction primary;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${l10n.landingHeroTitleLead}\n'),
                TextSpan(
                  text: l10n.landingHeroTitleAccent,
                  style: LandingText.accentDisplay(context),
                ),
              ],
            ),
            style: LandingText.display(context),
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            l10n.landingHeroBody,
            style: LandingText.lead(context).copyWith(
              // The copy can sit over the photograph in RTL; a soft shadow
              // keeps it legible without covering the artwork.
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
        if (layout.compact)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LandingButton(
                label: primary.label,
                icon: primary.icon,
                onPressed: primary.onPressed,
              ),
              const SizedBox(height: 10),
              LandingButton(
                label: l10n.landingViewGithub,
                icon: Icons.arrow_outward,
                variant: LandingButtonVariant.secondary,
                onPressed: () =>
                    openExternalLink(context, AppLinks.githubRepository),
              ),
            ],
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              LandingButton(
                label: primary.label,
                icon: primary.icon,
                onPressed: primary.onPressed,
              ),
              LandingButton(
                label: l10n.landingViewGithub,
                icon: Icons.arrow_outward,
                variant: LandingButtonVariant.secondary,
                onPressed: () =>
                    openExternalLink(context, AppLinks.githubRepository),
              ),
            ],
          ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 18,
          runSpacing: 10,
          children: [
            _TrustItem(
              icon: Icons.dns_outlined,
              label: l10n.landingTrustSelfHosted,
            ),
            _TrustItem(
              icon: Icons.visibility_outlined,
              label: l10n.landingTrustWatchOnly,
            ),
            _TrustItem(icon: Icons.code, label: l10n.landingTrustOpenSource),
          ],
        ),
        if (layout.compact) ...[
          const SizedBox(height: 10),
          // Below the split breakpoint the glass-coin panel gets its own stage
          // under the copy instead of sitting behind the primary buttons.
          SizedBox(
            width: double.infinity,
            height: 230,
            child: Hero3DScene(
              scrollController: scrollController,
              embedded: true,
            ),
          ),
        ],
      ],
    );

    // The hero carries the promise, not a product capture. The portfolio card
    // lives in the first product chapter, where its figures are explained.
    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 660),
      child: copy,
    );

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: Hero3DScene(
            scrollController: scrollController,
            showPanel: !layout.compact,
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                // The scrim follows the copy, not the scene: in RTL the text
                // sits on the right and needs the dark side there, while the
                // coin itself is never mirrored.
                begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
                end: rtl ? Alignment.centerLeft : Alignment.centerRight,
                colors: !layout.heroSplit
                    ? [
                        LandingPalette.bg,
                        LandingPalette.bg.withValues(alpha: 0.86),
                        LandingPalette.bg.withValues(alpha: 0.42),
                        LandingPalette.bg.withValues(alpha: 0.08),
                      ]
                    : [
                        LandingPalette.bg,
                        LandingPalette.bg.withValues(alpha: 0.93),
                        LandingPalette.bg.withValues(alpha: 0.34),
                        LandingPalette.bg.withValues(alpha: 0),
                      ],
                stops: const [0, 0.36, 0.7, 1],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  LandingPalette.bg.withValues(alpha: 0.9),
                  LandingPalette.bg,
                ],
                stops: const [0, 0.72, 0.94, 1],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: layout.gutter,
          ).copyWith(top: layout.heroTop, bottom: layout.heroBottom),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: layout.contentMax,
                minHeight: layout.heroSplit ? 560 : 0,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: content,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: LandingPalette.accent),
        const SizedBox(width: 7),
        Text(
          label,
          style: LandingText.small.copyWith(
            fontSize: 12,
            color: LandingPalette.text.withValues(alpha: 0.72),
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 10,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
