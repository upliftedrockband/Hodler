import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/core/widgets/responsive_max_width.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/presentation/wallets/wallet_card_view.dart';
import 'package:hodler/features/dashboard/presentation/wallets/wallet_connection_form.dart';

class ConnectedWallets extends StatefulWidget {
  const ConnectedWallets({super.key});

  @override
  State<ConnectedWallets> createState() => _ConnectedWalletsState();
}

class _ConnectedWalletsState extends State<ConnectedWallets> {
  final notificationService = getIt<NotificationService>();
  List<dynamic> _lastKnownWallets = [];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: (context, state) {
        if (state is WalletsError) {
          notificationService.error(context, state.message);
        }
      },
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        buildWhen: (prev, curr) =>
            curr is WalletsLoading ||
            curr is WalletsLoaded ||
            curr is WalletsError,
        builder: (context, state) {
          // Update last known wallets when loaded
          if (state is WalletsLoaded) {
            _lastKnownWallets = state.wallets;
          }

          // Use last known wallets for error state
          final wallets = state is WalletsLoaded
              ? state.wallets
              : (state is WalletsError ? _lastKnownWallets : []);

          final sectionHeader = SectionHeader(
            title: l10n.connectedWallets,
            icon: Icons.wallet,
          );

          if (state is WalletsLoading && _lastKnownWallets.isEmpty) {
            return const LoadingIndicator();
          }

          // Show empty state or wallet list
          if (wallets.isEmpty) {
            return ResponsiveMaxWidth(
              child: Column(
                children: [
                  sectionHeader,
                  Gaps.gap16,
                  Image.asset(
                    'assets/images/empty_wallet.png',
                    width: 120,
                    height: 120,
                  ),
                  Gaps.gap16,
                  Text(l10n.noWalletsConnected,
                      style: const TextStyle(fontSize: 18)),
                  Gaps.gap8,
                  Text(l10n.connectFirstWallet),
                  Gaps.gap16,
                  _buildConnectWalletButton(context),
                  Gaps.gap16,
                ],
              ),
            );
          }

          return ResponsiveMaxWidth(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SectionHeader(
                        title: l10n.connectedWallets, icon: Icons.wallet),
                    _buildConnectWalletButton(context),
                  ],
                ),
                Gaps.gap16,
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: wallets.length,
                  separatorBuilder: (_, __) => Gaps.gap12,
                  itemBuilder: (context, i) =>
                      WalletCardView(wallet: wallets[i]),
                ),
                Gaps.gap16
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildConnectWalletButton(BuildContext context) {
    return IconButton(
      onPressed: _onConnectWallet,
      icon: const Icon(Icons.add_rounded),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(UiConstants.radiusLg),
        ),
      ),
    );
  }

  void _onConnectWallet() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConnectWalletForm(
          onSubmit: (address, name, emoji, color) {
            final avatarColor = FormattingService.colorToHex(color);

            context
                .read<PortfolioBloc>()
                .add(ConnectWallet(address, name, emoji, avatarColor));
          },
        ),
      ),
    );
  }
}
