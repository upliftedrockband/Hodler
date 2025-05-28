import 'package:flutter/material.dart';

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
            const Text(
              'No Transactions',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'You still didn\'t add any transactions, start by adding them manually via plus button below or import them automatically from a crypto wallet or an exchange!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: onConnectCryptoWallet,
              child: const Text('Import From Exchange'),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: onConnectCryptoExchange,
              child: const Text('Sync From Bitcoin Wallet'),
            ),
          ],
        ),
      ),
    );
  }
}
