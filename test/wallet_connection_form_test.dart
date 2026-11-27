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
import 'package:hodler/features/wallets/domain/wallet_type.dart';
import 'package:hodler/features/wallets/presentation/bitcoin_address_input_field.dart';
import 'package:hodler/features/wallets/presentation/wallet_connection_form.dart';
import 'package:hodler/l10n/app_localizations.dart';

class _CapturingPortfolioService extends PortfolioService {
  _CapturingPortfolioService() : super(Dio());

  List<String>? capturedAddresses;
  String? capturedName;

  @override
  Future<Either<bool, String>> connectWallet({
    required List<String> addresses,
    required String name,
    required String emoji,
    required String color,
    bool treatTransactionsAsInvestments = false,
  }) async {
    capturedAddresses = addresses;
    capturedName = name;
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

Future<void> _pumpForm(
  WidgetTester tester, {
  Size size = const Size(400, 800),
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
        home: Scaffold(body: ConnectWalletForm(walletTypes: walletTypes)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _enterAddress(WidgetTester tester, String address) async {
  await tester.enterText(
    find.descendant(
      of: find.byType(BitcoinAddressInputField),
      matching: find.byType(TextField),
    ),
    address,
  );
  await tester.pumpAndSettle();
}

Future<void> _tapConnect(WidgetTester tester) async {
  final connectButton = find.widgetWithText(ElevatedButton, 'Connect Wallet');
  await tester.ensureVisible(connectButton);
  await tester.pumpAndSettle();
  await tester.tap(connectButton);
  await tester.pump();
}

void main() {
  testWidgets('offers BitBox and manual entry', (tester) async {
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

    await _enterAddress(tester, 'bc1qsingleoption');
    await tester.pumpAndSettle();
    await _tapConnect(tester);

    expect(portfolio.capturedAddresses, ['bc1qsingleoption']);
  });

  testWidgets('manual entry forwards the typed address', (tester) async {
    final portfolio = _CapturingPortfolioService();
    await _pumpForm(tester, portfolioService: portfolio);

    await tester.tap(find.text('Manual Entry'));
    await tester.pumpAndSettle();
    await _enterAddress(tester, 'bc1qmanualaddress');
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextField>(find.byType(TextField).last);
    expect(nameField.controller?.text, isNotEmpty);

    await _tapConnect(tester);

    expect(portfolio.capturedAddresses, ['bc1qmanualaddress']);
  });

  testWidgets('BitBox opens the watch-only descriptor form', (tester) async {
    await _pumpForm(tester);

    await tester.tap(find.text('BitBox'));
    await tester.pumpAndSettle();

    expect(find.text('Where to find it'), findsOneWidget);
    expect(
      find.textContaining('Account info → View account details'),
      findsOneWidget,
    );
    expect(find.text('Descriptor (wpkh) or xpub'), findsWidgets);
    expect(find.byType(BitcoinAddressInputField), findsOneWidget);

    final nameField = tester.widget<TextField>(find.byType(TextField).last);
    expect(nameField.controller?.text, 'BitBox Wallet');
  });

  testWidgets('BitBox forwards the descriptor as a single address', (
    tester,
  ) async {
    final portfolio = _CapturingPortfolioService();
    await _pumpForm(tester, portfolioService: portfolio);

    await tester.tap(find.text('BitBox'));
    await tester.pumpAndSettle();

    const descriptor =
        "wpkh([56f89c3e/84'/0'/0']xpub6DS8bfs9fkUkkU6jann1aP9RPeoob46oiGZTgB6Ny67e5H2zz7FwKbGQ327JyGwv3YCLfgYor3FQCsUo5jk5s8T5J72ezGWD2BD8cW71n89/<0;1>/*)#c48k0cht";
    await _enterAddress(tester, descriptor);
    await _tapConnect(tester);

    expect(portfolio.capturedAddresses, [descriptor]);
    expect(portfolio.capturedName, 'BitBox Wallet');
  });

  testWidgets('the BitBox wallet name can be changed before connecting', (
    tester,
  ) async {
    final portfolio = _CapturingPortfolioService();
    await _pumpForm(tester, portfolioService: portfolio);

    await tester.tap(find.text('BitBox'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'Cold storage');
    await tester.pumpAndSettle();
    await _enterAddress(tester, 'wpkh(xpub123)');
    await _tapConnect(tester);

    expect(portfolio.capturedName, 'Cold storage');
  });

  testWidgets('a single BitBox option prefills the default name', (
    tester,
  ) async {
    await _pumpForm(tester, walletTypes: const [WalletType.bitbox]);

    expect(find.text('Where to find it'), findsOneWidget);
    final nameField = tester.widget<TextField>(find.byType(TextField).last);
    expect(nameField.controller?.text, 'BitBox Wallet');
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
