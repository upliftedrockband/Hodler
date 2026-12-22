import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_sync_status.dart';
import 'package:hodler/features/wallets/presentation/wallet_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

const _address = 'bc1qh3z8k2vq7m4x9p6r5t0n2w8c4j7d6s5f9g3h2k';

BitcoinWalletDto _wallet(BitcoinWalletSyncStatus status) => BitcoinWalletDto(
  id: 'w1',
  walletName: 'Coldcard',
  addresses: const [_address],
  balance: 0.4,
  connectedDate: DateTime(2024, 3, 12),
  lastSynced: status == BitcoinWalletSyncStatus.syncing
      ? null
      : DateTime(2026, 11, 27, 9, 41),
  syncStatus: status,
  transactions: const [],
  totalTransactionCount: 2,
  icon: 'bitcoin',
  color: '#FC9E30',
);

Future<void> _pump(WidgetTester tester, BitcoinWalletDto wallet) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemes.darkTheme,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: WalletDetailsPage(wallet: wallet),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows Syncing until the first successful sync', (tester) async {
    await _pump(tester, _wallet(BitcoinWalletSyncStatus.syncing));

    expect(find.text('Syncing'), findsOneWidget);
    expect(find.text('Sync failed'), findsNothing);
    expect(find.text('Retry sync'), findsNothing);
  });

  testWidgets('shows Sync failed in red and offers a retry action', (
    tester,
  ) async {
    await _pump(tester, _wallet(BitcoinWalletSyncStatus.failed));

    expect(find.text('Sync failed'), findsOneWidget);
    expect(find.text('Retry sync'), findsOneWidget);
    final label = tester.widget<Text>(find.text('Sync failed'));
    expect(label.style?.color, AppThemes.error);
  });

  testWidgets('names an invalid wallet address on failure', (tester) async {
    final wallet = _wallet(BitcoinWalletSyncStatus.failed);
    final invalid = BitcoinWalletDto(
      id: wallet.id,
      walletName: wallet.walletName,
      addresses: wallet.addresses,
      balance: wallet.balance,
      connectedDate: wallet.connectedDate,
      lastSynced: wallet.lastSynced,
      syncStatus: BitcoinWalletSyncStatus.failed,
      syncFailureCode: 'invalid_address',
      transactions: const [],
      totalTransactionCount: 0,
      icon: wallet.icon,
      color: wallet.color,
    );
    await _pump(tester, invalid);

    expect(find.text('Invalid wallet address'), findsOneWidget);
    expect(find.text('Retry sync'), findsOneWidget);
  });

  testWidgets('shows Synced after a successful sync', (tester) async {
    await _pump(tester, _wallet(BitcoinWalletSyncStatus.synced));

    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('Retry sync'), findsNothing);
  });

  testWidgets('updates when the portfolio bloc receives a new wallet status', (
    tester,
  ) async {
    await getIt.reset();
    final service = _FakePortfolioService();
    final bloc = PortfolioBloc(service);
    getIt.registerSingleton<PortfolioBloc>(bloc);
    addTearDown(() async {
      await bloc.close();
      await getIt.reset();
    });

    await _pump(tester, _wallet(BitcoinWalletSyncStatus.syncing));
    expect(find.text('Syncing'), findsOneWidget);

    service.wallets = [_wallet(BitcoinWalletSyncStatus.failed)];
    bloc.add(const LoadConnectedWallets());
    await tester.pumpAndSettle();

    expect(find.text('Sync failed'), findsOneWidget);
    expect(find.text('Retry sync'), findsOneWidget);
  });

  test('wallet DTO reads the numeric status and derives it for old payloads', () {
    final failed = BitcoinWalletDto.fromJson({
      'id': 'w1',
      'walletName': 'Wallet',
      'addresses': [_address],
      'balance': 0.4,
      'connectedDate': '2024-03-12T00:00:00Z',
      'lastSynced': '2026-11-27T09:41:00Z',
      'syncStatus': 2,
      'transactions': [],
      'icon': 'bitcoin',
      'color': '#FC9E30',
    });
    expect(failed.syncStatus, BitcoinWalletSyncStatus.failed);

    final legacy = BitcoinWalletDto.fromJson({
      'id': 'w1',
      'walletName': 'Wallet',
      'addresses': [_address],
      'balance': 0.4,
      'connectedDate': '2024-03-12T00:00:00Z',
      'lastSynced': null,
      'transactions': [],
      'icon': 'bitcoin',
      'color': '#FC9E30',
    });
    expect(legacy.syncStatus, BitcoinWalletSyncStatus.syncing);
  });
}


class _FakePortfolioService extends PortfolioService {
  _FakePortfolioService() : super(Dio());

  List<BitcoinWalletDto> wallets = [];

  @override
  Future<Either<List<BitcoinWalletDto>, String>> getConnectedWallets() async =>
      Left(wallets);
}
