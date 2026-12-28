import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/donate_bitcoin_dialog.dart';
import 'package:hodler/core/widgets/hodler_buttons.dart';
import 'package:hodler/core/widgets/settings_section_header.dart';
import 'package:hodler/core/widgets/support_service_button.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/application/settings_state.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Community and voluntary support actions shown at the bottom of settings.
///
/// Wording follows German/EU consumer-protection expectations: support is
/// explicitly voluntary, provides no consideration, is not tax-deductible, and
/// leaves the app before a third-party payment page opens.
class CommunitySupportSection extends StatelessWidget {
  const CommunitySupportSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(
            icon: Icons.favorite_border,
            title: l10n.communityAndSupport,
          ),
          const Divider(indent: 16, endIndent: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              // Two actions side by side keep a readable measure where a single
              // full-width column would stretch the buttons into slabs.
              final wide = constraints.maxWidth >= 600;
              final github = _CommunityActionCard(
                icon: Icons.star_outline,
                title: l10n.githubStarTitle,
                description: l10n.githubStarSubtitle,
                actions: SecondaryButton(
                  label: l10n.githubStarButton,
                  icon: Icons.open_in_new,
                  onPressed: () =>
                      openExternalLink(context, AppLinks.githubRepository),
                ),
              );
              // The same two provider buttons the public landing page uses,
              // in their own brand fills, so a visitor who already saw the tip
              // options recognises them here.
              final coffee = SupportServiceButton.coffee(
                label: l10n.supportCoffeeButton,
                onPressed: () =>
                    openExternalLink(context, AppLinks.buyMeACoffee),
              );
              final kofi = SupportServiceButton.kofi(
                label: l10n.supportKofiButton,
                onPressed: () => openExternalLink(context, AppLinks.koFi),
              );
              final patreon = SupportServiceButton.patreon(
                label: l10n.supportPatreonButton,
                onPressed: () => openExternalLink(context, AppLinks.patreon),
              );
              // Bitcoin stays on this device: the button opens the project's
              // on-chain address in a dialog instead of a provider website.
              // The presets follow the portfolio's display currency, so the
              // dialog opens with the same price the rest of the app shows.
              final bitcoin = SupportServiceButton.bitcoin(
                label: l10n.supportBitcoinButton,
                tooltip: l10n.supportBitcoinTooltip,
                onPressed: () {
                  final presets = _donationPresets(context);
                  showDonateBitcoinDialog(
                    context,
                    currency: presets.currency,
                    bitcoinPrice: presets.price,
                  );
                },
              );
              final support = _CommunityActionCard(
                icon: Icons.local_cafe_outlined,
                title: l10n.donateTitle,
                description: l10n.donateSubtitle,
                // The same provider buttons the landing uses: they fill the
                // card's content width instead of leaving a dead column beside it.
                actions: SupportServiceButtons(
                  coffee: coffee,
                  kofi: kofi,
                  patreon: patreon,
                  bitcoin: bitcoin,
                  // The card's own content measure, not the section's: in the
                  // two-column layout this card is only half the width.
                  stacked: SupportServiceButtons.stacksAt(
                    (wide
                            ? (constraints.maxWidth - 1) / 2
                            : constraints.maxWidth) -
                        _CommunityActionCard.horizontalPadding * 2,
                  ),
                ),
              );

              // The legal note is a footnote for the support action. Keeping it
              // outside the action cards means it never stretches the shorter
              // card into a column of empty space.
              final legalNote = Padding(
                padding: EdgeInsets.fromLTRB(
                  context.spacing.lg,
                  0,
                  context.spacing.lg,
                  context.spacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Text(
                    l10n.donationLegalNote,
                    textAlign: TextAlign.start,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      height: 1.55,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );

              if (wide) {
                // The legal note sits under the shorter GitHub action instead
                // of at the foot of the card: both columns then end at about
                // the same height and the support buttons have no dead glass
                // below them.
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [github, legalNote],
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      indent: 8,
                      endIndent: 8,
                      color: Theme.of(context).dividerColor,
                    ),
                    Expanded(child: support),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  github,
                  const Divider(indent: 16, endIndent: 16),
                  support,
                  legalNote,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// The currency and, when the dashboard already has it, the live bitcoin
  /// price that price the donation presets.
  ///
  /// The summary is the authority: its `currentBitcoinPrice` is in the display
  /// currency, so the tiles match the rest of the app without a network call.
  /// Before the summary loads (or in a tree without providers, such as a widget
  /// test) the settings selection supplies the currency and the dialog asks the
  /// public route instead.
  ({FiatCurrency currency, double? price}) _donationPresets(
    BuildContext context,
  ) {
    final summary = context.read<PortfolioBloc?>()?.summary;
    final price = summary?.currentBitcoinPrice;
    if (price != null &&
        price.fiatCurrency != FiatCurrency.none &&
        price.amount > 0) {
      return (currency: price.fiatCurrency, price: price.amount);
    }

    final settings = context.read<SettingsBloc?>()?.state;
    return (
      currency: settings is SettingsLoaded
          ? settings.displayCurrency
          : FiatCurrency.usDollar,
      price: null,
    );
  }
}

class _CommunityActionCard extends StatelessWidget {
  static const double horizontalPadding = 16;

  final IconData icon;
  final String title;
  final String description;
  final Widget actions;

  const _CommunityActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        horizontalPadding,
        12,
        horizontalPadding,
        16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppThemes.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: AppThemes.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.start,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      textAlign: TextAlign.start,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.5,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Actions own their width: the support row stretches to the card's
          // content edge, while a single community action keeps its own measure.
          actions,
        ],
      ),
    );
  }
}
