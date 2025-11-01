import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/wallet_details_page.dart';
import 'package:intl/intl.dart';

import '../../application/portfolio/portfolio_bloc.dart';
import '../../application/portfolio/portfolio_event.dart';

class WalletCardView extends StatelessWidget {
  final BitcoinWalletDto wallet;

  const WalletCardView({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    var lastSynced = wallet.lastSynced != null
        ? 'Last Synced: ${DateFormat.yMMMd().add_Hm().format(wallet.lastSynced!)}'
        : 'Last Synced: Never';

    // TODO: Calculate actual USD value from wallet.balance * current BTC price
    var usdAmount = '\$--';

    return GestureDetector(
        onTap: _onConnectedWalletTap(context, wallet),
        child: Dismissible(
          key: Key(wallet.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            color: Colors.red,
            child: const Padding(
              padding: EdgeInsets.only(right: 20),
              child: Icon(Icons.delete, color: Colors.white),
            ),
          ),
          confirmDismiss: (_) async {
            return await showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Disconnect Wallet'),
                content: const Text(
                    'Are you sure you want to disconnect this wallet?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Disconnect',
                          style: TextStyle(color: Colors.red))),
                ],
              ),
            );
          },
          onDismissed: (_) {
            context.read<PortfolioBloc>().add(DisconnectWallet(wallet.id));
          },
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.tertiary,
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(int.parse(
                              wallet.color.replaceFirst('#', '0xff'))),
                          child: Text(
                            wallet.icon,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.45,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                wallet.walletName,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.0,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Address: ${FormattingService.shorten(wallet.address)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSecondary,
                                      fontFamily: 'Inter',
                                      letterSpacing: 0.0,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lastSynced,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSecondary,
                                      fontFamily: 'Inter',
                                      letterSpacing: 0.0,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                FormattingService.bitcoinAmount(wallet.balance),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontFamily: 'Inter Tight',
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      letterSpacing: 0.0,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                usdAmount,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      letterSpacing: 0.0,
                                    ),
                              ),
                              const SizedBox(height: 23),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }

  VoidCallback _onConnectedWalletTap(
    BuildContext context,
    BitcoinWalletDto wallet,
  ) {
    return () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WalletDetailsPage(wallet: wallet)),
        );
  }
}
