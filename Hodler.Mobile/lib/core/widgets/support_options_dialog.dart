import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/bottom_sheet_header.dart';
import 'package:hodler/core/widgets/donate_bitcoin_dialog.dart';
import 'package:hodler/core/widgets/support_service_button.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// How the support routes reach the visitor. A phone gets a sheet, matching
/// every other task in the app; a wider window keeps a centred dialog.
enum SupportOptionsPresentation { dialog, sheet }

/// Opens the voluntary support routes: Buy Me a Coffee, Ko-fi, Patreon,
/// Liberapay and Bitcoin.
///
/// The landing page and the settings community card both keep their support
/// surface compact with a single trigger and open this chooser instead of
/// listing five brand buttons inline. The Bitcoin option hands off to
/// [showDonateBitcoinDialog] after this surface closes, so [currency] and
/// [bitcoinPrice] are passed through for its presets.
Future<void> showSupportOptionsDialog(
  BuildContext context, {
  FiatCurrency currency = FiatCurrency.usDollar,
  double? bitcoinPrice,
}) async {
  final hostContext = context;

  void openBitcoin(NavigatorState navigator) {
    navigator.pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!hostContext.mounted) return;
      showDonateBitcoinDialog(
        hostContext,
        currency: currency,
        bitcoinPrice: bitcoinPrice,
      );
    });
  }

  if (MediaQueryService.isCompact(context)) {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (sheetContext) => SupportOptionsDialog(
        presentation: SupportOptionsPresentation.sheet,
        onBitcoin: () => openBitcoin(Navigator.of(sheetContext)),
      ),
    );
    return;
  }

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => SupportOptionsDialog(
      onBitcoin: () => openBitcoin(Navigator.of(dialogContext)),
    ),
  );
}

/// The support chooser surface. Its buttons keep the providers' brand fills
/// and open the provider's site, except Bitcoin, which opens the on-chain
/// donation form inside the app.
class SupportOptionsDialog extends StatelessWidget {
  const SupportOptionsDialog({
    super.key,
    this.presentation = SupportOptionsPresentation.dialog,
    required this.onBitcoin,
  });

  final SupportOptionsPresentation presentation;
  final VoidCallback onBitcoin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    final routes = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SupportServiceButton.coffee(
          label: l10n.supportCoffeeButton,
          onPressed: () => openExternalLink(context, AppLinks.buyMeACoffee),
        ),
        const SizedBox(height: 12),
        SupportServiceButton.kofi(
          label: l10n.supportKofiButton,
          onPressed: () => openExternalLink(context, AppLinks.koFi),
        ),
        const SizedBox(height: 12),
        SupportServiceButton.patreon(
          label: l10n.supportPatreonButton,
          onPressed: () => openExternalLink(context, AppLinks.patreon),
        ),
        const SizedBox(height: 12),
        SupportServiceButton.liberapay(
          label: l10n.supportLiberapayButton,
          onPressed: () => openExternalLink(context, AppLinks.liberapay),
        ),
        const SizedBox(height: 12),
        SupportServiceButton.bitcoin(
          label: l10n.supportBitcoinButton,
          tooltip: l10n.supportBitcoinTooltip,
          onPressed: onBitcoin,
        ),
        const SizedBox(height: 20),
        Text(
          l10n.donationLegalNote,
          textAlign: TextAlign.start,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11.5,
            height: 1.55,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );

    if (presentation == SupportOptionsPresentation.sheet) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Container(
            decoration: context.glassBottomSheet,
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BottomSheetHeader(
                              title: l10n.donateTitle,
                              closeTooltip: l10n.close,
                            ),
                            const SizedBox(height: 2),
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: Text(
                                l10n.donateSubtitle,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.5,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                        child: routes,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Dialog(
      backgroundColor: cs.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 520, maxHeight: maxHeight),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _SupportHeader(
                title: l10n.donateTitle,
                body: l10n.donateSubtitle,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: routes,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportHeader extends StatelessWidget {
  const _SupportHeader({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: AppThemes.raised(context, 0.035),
      padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: AppLocalizations.of(context)!.close,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
