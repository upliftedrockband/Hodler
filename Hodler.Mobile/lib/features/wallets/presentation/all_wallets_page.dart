import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/wallets/presentation/connected_wallets.dart';
import 'package:hodler/features/wallets/presentation/wallet_edit_sheet.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Every connected wallet, reached from the dashboard's "See all".
///
/// The dashboard caps its source area at three rows, so this page is where the
/// rest live. It shares [ConnectedWallets] with the dashboard, which means the
/// swipe to edit or disconnect, the pricing and the privacy masking behave
/// identically on both surfaces. The list is re-read from [PortfolioBloc] after
/// every change, so the dashboard behind it is already correct on pop.
class AllWalletsPage extends StatefulWidget {
  /// The wallets the dashboard had loaded, used for the first paint.
  final List<BitcoinWalletDto> wallets;

  const AllWalletsPage({super.key, required this.wallets});

  @override
  State<AllWalletsPage> createState() => _AllWalletsPageState();
}

class _AllWalletsPageState extends State<AllWalletsPage> {
  late List<BitcoinWalletDto> _wallets;
  PortfolioSummaryDto? _summary;

  @override
  void initState() {
    super.initState();
    _wallets = List.of(widget.wallets);
    final state = context.read<PortfolioBloc>().state;
    if (state is PortfolioSummaryLoaded) {
      _summary = state.portfolioSummary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;

    return BlocListener<PortfolioBloc, PortfolioState>(
      listenWhen: (previous, current) =>
          current is WalletsLoaded || current is PortfolioSummaryLoaded,
      listener: (context, state) {
        if (state is WalletsLoaded) {
          setState(() => _wallets = state.wallets);
        } else if (state is PortfolioSummaryLoaded) {
          setState(() => _summary = state.portfolioSummary);
        }
      },
      child: PrivacyBuilder(
        builder: (context, valuesHidden) => Scaffold(
          extendBodyBehindAppBar: true,
          appBar: HodlerAppBar(
            title: l10n.connectedWallets,
            actions: const [PrivacyToggleButton()],
          ),
          body: ListView(
            padding: glassAppBarInset(
              context,
            ).add(const EdgeInsets.only(top: 8, bottom: 32)),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          l10n.insightsAllWalletsHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            height: 1.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_wallets.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            l10n.noWalletsConnected,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        )
                      else
                        ConnectedWallets(
                          wallets: _wallets,
                          currentBitcoinPrice: _summary?.currentBitcoinPrice,
                          onDisconnect: _disconnect,
                          onEdit: _edit,
                          valuesHidden: valuesHidden,
                          showHeader: false,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Removes the row in the same frame as the dismissal, then lets the bloc
  /// reload the portfolio so the dashboard agrees.
  void _disconnect(BitcoinWalletDto wallet) {
    setState(() {
      _wallets = [
        for (final candidate in _wallets)
          if (candidate.id != wallet.id) candidate,
      ];
    });
    context.read<PortfolioBloc>().add(DisconnectWallet(wallet.id));
  }

  void _edit(BitcoinWalletDto wallet) {
    WalletEditSheet.show(context, wallet);
  }
}
