import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/core/services/notification_service.dart';
import 'package:identity_demo/core/utils/dependency_injection.dart';
import 'package:identity_demo/core/widgets/loading_indicator.dart';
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
    return BlocBuilder<PortfolioBloc, PortfolioState>(
      buildWhen: (prev, curr) =>
          curr is WalletsLoading ||
          curr is WalletsLoaded ||
          curr is WalletsError,
      builder: (context, state) {
        const separator = const SizedBox(height: 16);
        const sectionHeader = const SectionHeader(
          title: 'Connected Wallets',
          icon: Icons.wallet,
        );

        if (state is WalletsLoading) {
          return const LoadingIndicator();
        } else if (state is WalletsError) {
          return Column(
            children: [
              sectionHeader,
              separator,
              Text(state.message, style: TextStyle(color: Colors.red)),
              separator,
              _buildConnectWalletButton(context),
              separator,
            ],
          );
        } else if (state is WalletsLoaded) {
          final wallets = state.wallets;
          if (wallets.isEmpty) {
            return Column(
              children: [
                sectionHeader,
                separator,
                Image.asset('assets/images/empty_wallet.png',
                    width: 120, height: 120),
                separator,
                const Text('No wallets connected yet.',
                    style: TextStyle(fontSize: 18)),
                const SizedBox(height: 8),
                const Text('Connect your first wallet to get started!'),
                separator,
                _buildConnectWalletButton(context),
                separator,
              ],
            );
          }
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SectionHeader(
                      title: 'Connected Wallets', icon: Icons.wallet),
                  _buildConnectWalletButton(context),
                ],
              ),
              separator,
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: wallets.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => WalletCardView(wallet: wallets[i]),
              ),
            ],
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
      icon: Icon(Icons.add_rounded),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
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
              )),
    );
  }
}
