import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_value_chart_dto.dart';
import 'package:hodler/features/wallets/data/wallet_connect_service.dart';
import 'package:hodler/features/wallets/domain/wallet_connect_result.dart';
import 'package:hodler/features/wallets/presentation/bitcoin_address_input_field.dart';
import 'package:hodler/features/wallets/presentation/wallet_connection_form.dart';
import 'package:hodler/l10n/app_localizations.dart';

class _CapturingPortfolioService extends PortfolioService {
  _CapturingPortfolioService() : super(Dio());

  List<String>? capturedAddresses;

  @override
  Future<Either<bool, String>> connectWallet({
    required List<String> addresses,
    required String name,
    required String emoji,
    required String color,
    bool treatTransactionsAsInvestments = false,
  }) async {
    capturedAddresses = addresses;
    return const Left(true);
  }

  @override
  Future<Either<PortfolioSummaryDto, String>> getPortfolioSummary() async {
    return const Right('skip');
  }

  @override
  Future<Either<PortfolioValueChartDto, String>>
  getPortfolioValueChart() async {
    return const Right('skip');
  }

  @override
  Future<Either<List<BitcoinWalletDto>, String>> getConnectedWallets() async {
    return const Right('skip');
  }
}

class _FakeWalletConnectClient implements WalletConnectClient {
  _FakeWalletConnectClient({this.result});

  final WalletConnectResult? result;

  @override
  bool get isConfigured => true;

  @override
  Future<void> ensureConfiguration() async {}

  @override
  Future<WalletConnectRequest> createConnection() async {
    final value = result;
    return WalletConnectRequest(
      uri: 'wc:test@2?relay-protocol=irn&symKey=test',
      result: value != null
          ? Future<WalletConnectResult>.value(value)
          : Completer<WalletConnectResult>().future,
      cancel: () async {},
    );
  }

  @override
  Future<void> dispose() async {}
}

Future<void> _pumpForm(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  WalletConnectClient? walletConnectService,
  PortfolioService? portfolioService,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    BlocProvider<PortfolioBloc>.value(
      value: PortfolioBloc(portfolioService ?? PortfolioService(Dio())),
      child: MaterialApp(
        theme: AppThemes.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ConnectWalletForm(walletConnectService: walletConnectService),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'shows the treat transactions as investments option with info text',
    (tester) async {
      await _pumpForm(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Treat transactions as investments'), findsOneWidget);
      expect(
        find.textContaining('Incoming transactions count as buys'),
        findsOneWidget,
      );

      final checkbox = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(checkbox.value, isFalse);
    },
  );

  testWidgets('toggles the treat transactions as investments option', (
    tester,
  ) async {
    await _pumpForm(tester);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();

    final checkbox = tester.widget<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect(checkbox.value, isTrue);
  });

  testWidgets('scrolls instead of overflowing on short screens', (
    tester,
  ) async {
    await _pumpForm(tester, size: const Size(400, 480));

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsWidgets);
  });

  testWidgets('hides WalletConnect when no project is configured', (
    tester,
  ) async {
    await _pumpForm(tester);

    expect(find.text('Connect with WalletConnect'), findsNothing);
    expect(find.byType(BitcoinAddressInputField), findsOneWidget);
  });

  testWidgets('WalletConnect fills the address, name and imported addresses', (
    tester,
  ) async {
    final fake = _FakeWalletConnectClient(
      result: const WalletConnectResult(
        addresses: ['bc1qexampleaddress', 'bc1qchangeaddress'],
        walletName: 'Xverse',
      ),
    );
    await _pumpForm(tester, walletConnectService: fake);

    await tester.tap(find.text('Connect with WalletConnect'));
    await tester.pumpAndSettle();

    final addressField = tester.widget<BitcoinAddressInputField>(
      find.byType(BitcoinAddressInputField),
    );
    expect(addressField.controller.text, 'bc1qexampleaddress');

    final nameField = tester.widget<TextField>(find.byType(TextField).last);
    expect(nameField.controller?.text, 'Xverse');
    expect(
      find.text('Wallet connected. Review the details and tap Connect Wallet.'),
      findsOneWidget,
    );
  });

  testWidgets('editing the address after WalletConnect keeps the form usable', (
    tester,
  ) async {
    final fake = _FakeWalletConnectClient(
      result: const WalletConnectResult(
        addresses: ['bc1qexampleaddress'],
        walletName: 'Xverse',
      ),
    );
    await _pumpForm(tester, walletConnectService: fake);

    await tester.tap(find.text('Connect with WalletConnect'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(BitcoinAddressInputField),
        matching: find.byType(TextField),
      ),
      'bc1qmanualaddress',
    );
    await tester.pumpAndSettle();

    final addressField = tester.widget<BitcoinAddressInputField>(
      find.byType(BitcoinAddressInputField),
    );
    expect(addressField.controller.text, 'bc1qmanualaddress');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Connect Wallet forwards imported WalletConnect addresses', (
    tester,
  ) async {
    final portfolio = _CapturingPortfolioService();
    final fake = _FakeWalletConnectClient(
      result: const WalletConnectResult(
        addresses: ['bc1qexampleaddress', 'bc1qchangeaddress'],
        walletName: 'Xverse',
      ),
    );
    await _pumpForm(
      tester,
      walletConnectService: fake,
      portfolioService: portfolio,
    );

    await tester.tap(find.text('Connect with WalletConnect'));
    await tester.pumpAndSettle();

    final connectButton = find.widgetWithText(ElevatedButton, 'Connect Wallet');
    await tester.ensureVisible(connectButton);
    await tester.pumpAndSettle();
    await tester.tap(connectButton);
    await tester.pump();

    expect(portfolio.capturedAddresses, [
      'bc1qexampleaddress',
      'bc1qchangeaddress',
    ]);
  });
}
