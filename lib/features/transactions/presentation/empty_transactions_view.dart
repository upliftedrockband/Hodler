import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class EmptyTransactionsView extends StatelessWidget {
  final VoidCallback onConnectCryptoWallet;
  final VoidCallback onConnectCryptoExchange;

  const EmptyTransactionsView({
    super.key,
    required this.onConnectCryptoWallet,
    required this.onConnectCryptoExchange,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Center(
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.fromLTRB(10, 50, 10, 50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/empty_wallet.png',
              width: 120,
              height: 120,
            ),
            const SizedBox(height: 32),
            Text(
              l10n.noTransactionsTitle,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noTransactionsDescription,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: onConnectCryptoWallet,
              child: Text(l10n.importFromExchange),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: onConnectCryptoExchange,
              child: Text(l10n.syncFromBitcoinWallet),
            ),
          ],
        ),
      ),
    );
  }
}
