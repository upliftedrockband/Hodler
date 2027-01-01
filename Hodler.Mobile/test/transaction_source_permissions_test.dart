import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/transaction_details_page.dart';
import 'package:hodler/features/transactions/presentation/transaction_row.dart';
import 'package:hodler/l10n/app_localizations.dart';

TransactionInfoDto _transaction({TransactionSourceDto? source}) {
  const amount = FiatAmountDto(
    amount: 100,
    fiatCurrency: FiatCurrency.usDollar,
  );
  return TransactionInfoDto(
    id: 'tx-1',
    timestamp: DateTime(2026, 1, 1),
    btcAmount: 0.01,
    fiatAmount: amount,
    marketPrice: amount,
    type: TransactionType.received,
    source: source,
  );
}

TransactionSourceDto _walletSource({String? identifier}) =>
    TransactionSourceDto(
      identifier: identifier,
      name: 'Coldcard',
      type: TransactionSourceType.wallet,
    );

void main() {
  group('read-only wallet sources', () {
    test(
      'a wallet that is still connected keeps its on-chain row read-only',
      () {
        final transaction = _transaction(
          source: _walletSource(identifier: 'wallet-1'),
        );

        expect(transaction.isReadOnlyWalletSource({'wallet-1'}), isTrue);
      },
    );

    test('a wallet no longer in the connected list is an orphaned row', () {
      final transaction = _transaction(
        source: _walletSource(identifier: 'wallet-1'),
      );

      expect(transaction.isReadOnlyWalletSource({'wallet-2'}), isFalse);
    });

    test('an unknown connectivity list stays conservative', () {
      final transaction = _transaction(
        source: _walletSource(identifier: 'wallet-1'),
      );

      expect(transaction.isReadOnlyWalletSource(null), isTrue);
    });

    test('a wallet source without an identifier is unknown and deletable', () {
      final transaction = _transaction(source: _walletSource(identifier: null));

      expect(transaction.isReadOnlyWalletSource(null), isFalse);
      expect(transaction.isReadOnlyWalletSource(const {}), isFalse);
    });

    test('manual and exchange rows are never read-only wallet sources', () {
      final exchange = _transaction(
        source: TransactionSourceDto(
          identifier: 'exchange-1',
          name: 'Kraken',
          type: TransactionSourceType.cryptoExchange,
        ),
      );
      final manual = _transaction();

      expect(exchange.isReadOnlyWalletSource(null), isFalse);
      expect(manual.isReadOnlyWalletSource(null), isFalse);
    });
  });

  group('transactions page rows', () {
    Widget app(TransactionInfoDto transaction, {Set<String>? wallets}) {
      return MaterialApp(
        theme: AppThemes.darkTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TransactionRow(transaction, connectedWalletIds: wallets),
        ),
      );
    }

    Future<DismissDirection> directionFor(
      WidgetTester tester,
      TransactionInfoDto transaction, {
      Set<String>? wallets,
    }) async {
      await tester.pumpWidget(app(transaction, wallets: wallets));
      final dismissible = tester.widget<Dismissible>(find.byType(Dismissible));
      return dismissible.direction;
    }

    testWidgets('connected wallet rows stay fixed', (tester) async {
      final transaction = _transaction(
        source: _walletSource(identifier: 'wallet-1'),
      );

      expect(
        await directionFor(tester, transaction, wallets: {'wallet-1'}),
        DismissDirection.none,
      );
    });

    testWidgets('orphaned wallet rows can be swiped to delete', (tester) async {
      final transaction = _transaction(
        source: _walletSource(identifier: 'wallet-1'),
      );

      expect(
        await directionFor(tester, transaction, wallets: {'wallet-2'}),
        DismissDirection.startToEnd,
      );
    });

    testWidgets('unknown wallet rows can be swiped to delete', (tester) async {
      final transaction = _transaction(source: _walletSource());

      expect(
        await directionFor(tester, transaction, wallets: const {}),
        DismissDirection.startToEnd,
      );
    });

    testWidgets('manual rows keep edit and delete', (tester) async {
      expect(
        await directionFor(tester, _transaction()),
        DismissDirection.horizontal,
      );
    });
  });

  group('transaction details footer', () {
    Future<void> pumpDetails(
      WidgetTester tester,
      TransactionInfoDto transaction, {
      Set<String>? wallets,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemes.darkTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TransactionDetailsPage(
            transaction: transaction,
            connectedWalletIds: wallets,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('connected wallet rows only offer note editing', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        _transaction(source: _walletSource(identifier: 'wallet-1')),
        wallets: {'wallet-1'},
      );

      expect(find.text('Edit note'), findsOneWidget);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('manual rows hide on-chain details and verification', (
      tester,
    ) async {
      await pumpDetails(tester, _transaction());

      expect(find.text('ON-CHAIN'), findsNothing);
      expect(find.text('Tx hash'), findsNothing);
      expect(find.text('View on explorer'), findsNothing);
      expect(find.text('Verified against source ledger'), findsNothing);
    });

    testWidgets('exchange rows hide on-chain details and verification', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        _transaction(
          source: TransactionSourceDto(
            identifier: 'exchange-1',
            name: 'Kraken',
            type: TransactionSourceType.cryptoExchange,
          ),
        ),
      );

      expect(find.text('ON-CHAIN'), findsNothing);
      expect(find.text('View on explorer'), findsNothing);
      expect(find.text('Verified against source ledger'), findsNothing);
    });

    testWidgets('wallet rows keep on-chain details and verification', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        _transaction(source: _walletSource(identifier: 'wallet-1')),
        wallets: {'wallet-1'},
      );

      expect(find.text('ON-CHAIN'), findsOneWidget);
      expect(find.text('Tx hash'), findsOneWidget);
      expect(find.text('View on explorer'), findsOneWidget);
      expect(find.text('Verified against source ledger'), findsOneWidget);
    });

    testWidgets('orphaned wallet rows offer deletion', (tester) async {
      await pumpDetails(
        tester,
        _transaction(source: _walletSource(identifier: 'wallet-1')),
        wallets: {'wallet-2'},
      );

      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Edit note'), findsNothing);
    });
  });
}
