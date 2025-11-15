import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/core/services/notification_service.dart';
import 'package:identity_demo/core/utils/dependency_injection.dart';
import 'package:identity_demo/core/widgets/loading_indicator.dart';
import 'package:identity_demo/core/widgets/responsive_max_width.dart';
import 'package:identity_demo/core/widgets/section_header.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/wallet_card_view.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/wallet_connection_form.dart';

class ConnectedWallets extends StatefulWidget {
  const ConnectedWallets({super.key});

  @override
  State<ConnectedWallets> createState() => _ConnectedWalletsState();
}

class _ConnectedWalletsState extends State<ConnectedWallets> {
  final notificationService = getIt<NotificationService>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return BlocBuilder<PortfolioBloc, PortfolioState>(
      buildWhen: (prev, curr) =>
          curr is WalletsLoading ||
          curr is WalletsLoaded ||
          curr is WalletsError,
      builder: (context, state) {
        final sectionHeader = SectionHeader(
          title: l10n.connectedWallets,
          icon: Icons.wallet,
        );

        if (state is WalletsLoading) {
          return const LoadingIndicator();
        } else if (state is WalletsError) {
          return ResponsiveMaxWidth(
            child: Column(
              children: [
                sectionHeader,
                Gaps.gap16,
                Text(state.message, style: const TextStyle(color: Colors.red)),
                Gaps.gap16,
                _buildConnectWalletButton(context),
                Gaps.gap16,
              ],
            ),
          );
        } else if (state is WalletsLoaded) {
          final wallets = state.wallets;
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
                    const SectionHeader(
                        title: 'Connected Wallets', icon: Icons.wallet),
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
              ],
            ),
          );
        }
        // Default fallback
        return const SizedBox.shrink();
      },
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
