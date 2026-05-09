import 'package:flutter/material.dart';
import 'package:hodler/core/widgets/responsive_max_width.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/constants/ui_constants.dart';

class EmptyTransactionsView extends StatelessWidget {
  final VoidCallback onConnectCryptoWallet;
  final VoidCallback onConnectCryptoExchange;
  final VoidCallback onRestoreFromBackup;

  const EmptyTransactionsView({
    super.key,
    required this.onConnectCryptoWallet,
    required this.onConnectCryptoExchange,
    required this.onRestoreFromBackup,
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
            Gaps.gap24,
            Text(
              l10n.noTransactionsTitle,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Gaps.gap24,
            Text(
              l10n.noTransactionsDescription,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            Gaps.gap24,
            Gaps.gap24,
            ResponsiveMaxWidth(
              child: ElevatedButton(
                onPressed: onConnectCryptoWallet,
                child: Text(l10n.importFromExchange),
              ),
            ),
            Gaps.gap16,
            ResponsiveMaxWidth(
              child: ElevatedButton(
                onPressed: onConnectCryptoExchange,
                child: Text(l10n.syncFromBitcoinWallet),
              ),
            ),
            Gaps.gap16,
            ResponsiveMaxWidth(
              child: ElevatedButton(
                onPressed: onRestoreFromBackup,
                child: Text(l10n.restoreFromBackup),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
