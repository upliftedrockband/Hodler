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
import 'package:hodler/features/wallets/data/wallet_connector.dart';
import 'package:hodler/features/wallets/domain/wallet_connector_exception.dart';
import 'package:hodler/features/wallets/domain/wallet_type.dart';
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

class _FakeWalletConnector implements WalletConnector {
  _FakeWalletConnector({
    this.addresses = const [],
    this.failure,
    this.pairingCode,
    this.pending,
  });

  final List<String> addresses;
  final WalletConnectorFailure? failure;
  final String? pairingCode;
  final Completer<List<String>>? pending;
  final List<WalletType> requests = [];

  @override
  Future<List<String>> getBitcoinAddress(
    WalletType type, {
    void Function(String code)? onPairingCode,
  }) async {
    requests.add(type);
    if (pairingCode != null) onPairingCode?.call(pairingCode!);
    if (pending != null) return pending!.future;
    final failure = this.failure;
    if (failure != null) throw WalletConnectorException(failure);
    if (type == WalletType.manual) return const [];
    return addresses;
  }
}

Future<void> _pumpForm(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  WalletConnector? connector,
  PortfolioService? portfolioService,
  List<WalletType>? walletTypes,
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
          body: ConnectWalletForm(
            walletConnector: connector ?? _FakeWalletConnector(),
            walletTypes: walletTypes,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _enterManualAddress(WidgetTester tester, String address) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(BitcoinAddressInputField),
      matching: find.byType(TextField),
    ),
    address,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows only the implemented wallet options', (tester) async {
    await _pumpForm(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('BitBox'), findsOneWidget);
    expect(find.text('Manual Entry'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/wallets/bitbox.png')),
      findsOneWidget,
    );
    for (final label in ['Ledger', 'Trezor', 'Cake', 'Trust']) {
      expect(find.text(label), findsNothing);
    }
  });

  testWidgets('manual entry advances to the configuration step', (
    tester,
  ) async {
    await _pumpForm(tester);

    await tester.tap(find.text('Manual Entry'));
    await tester.pumpAndSettle();

    expect(find.byType(BitcoinAddressInputField), findsOneWidget);
    expect(find.text('Treat transactions as investments'), findsOneWidget);
    expect(find.text('Wallet Name'), findsOneWidget);
  });

  testWidgets('a single available wallet skips the selection step', (
    tester,
  ) async {
    await _pumpForm(tester, walletTypes: const [WalletType.manual]);

    expect(find.byType(BitcoinAddressInputField), findsOneWidget);
    expect(find.text('Manual Entry'), findsNothing);
    expect(find.text('Choose'), findsNothing);
    expect(find.text('Configure'), findsNothing);
    expect(find.text('Change wallet'), findsNothing);
  });

  testWidgets('a single available wallet still connects', (tester) async {
    final portfolio = _CapturingPortfolioService();
    await _pumpForm(
      tester,
      walletTypes: const [WalletType.manual],
      portfolioService: portfolio,
    );

    await _enterManualAddress(tester, 'bc1qsingleoption');
    await tester.pumpAndSettle();

    final connectButton = find.widgetWithText(ElevatedButton, 'Connect Wallet');
    await tester.ensureVisible(connectButton);
    await tester.pumpAndSettle();
    await tester.tap(connectButton);
    await tester.pump();

    expect(portfolio.capturedAddresses, ['bc1qsingleoption']);
  });

  testWidgets('manual entry forwards the typed address', (tester) async {
    final portfolio = _CapturingPortfolioService();
    await _pumpForm(tester, portfolioService: portfolio);

    await tester.tap(find.text('Manual Entry'));
    await tester.pumpAndSettle();
    await _enterManualAddress(tester, 'bc1qmanualaddress');
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextField>(find.byType(TextField).last);
    expect(nameField.controller?.text, isNotEmpty);

    final connectButton = find.widgetWithText(ElevatedButton, 'Connect Wallet');
    await tester.ensureVisible(connectButton);
    await tester.pumpAndSettle();
    await tester.tap(connectButton);
    await tester.pump();

    expect(portfolio.capturedAddresses, ['bc1qmanualaddress']);
  });

  testWidgets('BitBox fetches addresses and forwards all of them', (
    tester,
  ) async {
    final portfolio = _CapturingPortfolioService();
    final connector = _FakeWalletConnector(
      addresses: const ['bc1qexampleaddress', 'bc1qchangeaddress'],
    );
    await _pumpForm(tester, connector: connector, portfolioService: portfolio);

    await tester.tap(find.text('BitBox'));
    await tester.pumpAndSettle();

    expect(connector.requests, [WalletType.bitbox]);
    expect(find.text('bc1qexampleaddress'), findsOneWidget);
    expect(find.text('bc1qchangeaddress'), findsOneWidget);

    final nameField = tester.widget<TextField>(find.byType(TextField));
    expect(nameField.controller?.text, 'BitBox');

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

  testWidgets('shows the pairing code while the device waits', (tester) async {
    final pending = Completer<List<String>>();
    final connector = _FakeWalletConnector(
      pairingCode: 'a1b2c3d4',
      pending: pending,
    );
    await _pumpForm(tester, connector: connector);

    await tester.tap(find.text('BitBox'));
    await tester.pump();

    expect(find.text('a1b2c3d4'), findsOneWidget);
    expect(find.text('Confirm this code on your BitBox'), findsOneWidget);

    pending.complete(const ['bc1qexampleaddress']);
    await tester.pumpAndSettle();

    expect(find.text('a1b2c3d4'), findsNothing);
    expect(find.text('bc1qexampleaddress'), findsOneWidget);
  });

  testWidgets('unsupported BitBox falls back to manual entry', (tester) async {
    final connector = _FakeWalletConnector(
      failure: WalletConnectorFailure.unsupported,
    );
    await _pumpForm(tester, connector: connector);

    await tester.tap(find.text('BitBox'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Direct connection for this wallet is not available yet. '
        'Enter its address manually.',
      ),
      findsOneWidget,
    );
    expect(find.byType(BitcoinAddressInputField), findsOneWidget);
    final nameField = tester.widget<TextField>(find.byType(TextField).last);
    expect(nameField.controller?.text, 'BitBox');
  });

  testWidgets('browser-blocked BitBox falls back to manual entry', (
    tester,
  ) async {
    final connector = _FakeWalletConnector(
      failure: WalletConnectorFailure.blockedByBrowser,
    );
    await _pumpForm(tester, connector: connector);

    await tester.tap(find.text('BitBox'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Chrome and Edge hide security-key devices'),
      findsOneWidget,
    );
    expect(find.byType(BitcoinAddressInputField), findsOneWidget);
  });

  testWidgets('hardware failures stay on the selection step', (tester) async {
    final connector = _FakeWalletConnector(
      failure: WalletConnectorFailure.noDevice,
    );
    await _pumpForm(tester, connector: connector);

    await tester.tap(find.text('BitBox'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No supported wallet was found. Check the connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Manual Entry'), findsOneWidget);
    expect(find.byType(BitcoinAddressInputField), findsNothing);
  });

  testWidgets('toggles the treat transactions as investments option', (
    tester,
  ) async {
    await _pumpForm(tester);

    await tester.tap(find.text('Manual Entry'));
    await tester.pumpAndSettle();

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
}
