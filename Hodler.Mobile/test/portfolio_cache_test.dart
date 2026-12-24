import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/data/portfolio_cache_service.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/blockchain_transaction_status.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_value_chart_dto.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/transactions/domain/blockchain_transaction_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';

class _FakeCache implements PortfolioCacheService {
  PortfolioSummaryDto? summary;
  PortfolioValueChartDto? chart;
  List<BitcoinWalletDto>? wallets;
  List<ExchangeDto>? exchanges;

  PortfolioSummaryDto? savedSummary;
  PortfolioValueChartDto? savedChart;
  List<BitcoinWalletDto>? savedWallets;
  List<ExchangeDto>? savedExchanges;

  @override
  Future<PortfolioSummaryDto?> getSummary() async => summary;

  @override
  Future<PortfolioValueChartDto?> getChart() async => chart;

  @override
  Future<List<BitcoinWalletDto>?> getWallets() async => wallets;

  @override
  Future<List<ExchangeDto>?> getExchanges() async => exchanges;

  @override
  Future<void> saveSummary(PortfolioSummaryDto summary) async {
    savedSummary = summary;
  }

  @override
  Future<void> saveChart(PortfolioValueChartDto chart) async {
    savedChart = chart;
  }

  @override
  Future<void> saveWallets(List<BitcoinWalletDto> wallets) async {
    savedWallets = wallets;
  }

  @override
  Future<void> saveExchanges(List<ExchangeDto> exchanges) async {
    savedExchanges = exchanges;
  }
}

class _DashboardAdapter implements HttpClientAdapter {
  int chartRequests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = switch (options.path) {
      '/api/Portfolio/summary' => jsonEncode(_summaryJson()),
      '/api/Portfolio/valueChart' => jsonEncode(
        chartRequests++ == 0
            ? _chartJson()
            : _chartJson(portfolioValue: 30000, yearlyDelta: 9000),
      ),
      '/api/Portfolio/Wallets' => jsonEncode({
          'wallets': [_walletJson()],
        }),
      _ => '{}',
    };
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _fiat(double amount) => {
      'amount': amount,
      'fiatCurrency': FiatCurrency.euro.value,
    };

Map<String, dynamic> _summaryJson() => {
      'fiatNetInvested': _fiat(1000),
      'totalBitcoin': 0.5,
      'currentBitcoinPrice': _fiat(50000),
      'portfolioValue': _fiat(25000),
      'fiatReturnOnInvestment': _fiat(24000),
      'fiatReturnOnInvestmentPercentage': 12.5,
      'averageBitcoinPrice': _fiat(2000),
      'taxFreeFiatAmount': _fiat(100),
      'taxFreeFiatAmountPercentage': 4.2,
    };

Map<String, dynamic> _chartJson({
  double portfolioValue = 25000,
  double yearlyDelta = 5000,
}) => {
      'spots': [
        {
          'date': '2026-01-01T00:00:00.000Z',
          'portfolioValue': _fiat(20000),
        },
        {
          'date': '2026-02-01T00:00:00.000Z',
          'portfolioValue': _fiat(portfolioValue),
        },
      ],
      'portfolioValueInFiat': _fiat(portfolioValue),
      'fiatReturnOnInvestmentPercentage': 12.5,
      'yearlyPerformance': [
        {
          'year': 2026,
          'fiatDelta': yearlyDelta,
          'percentageChange': 25.0,
          'yearEndValue': _fiat(portfolioValue),
          'fiatNetInvested': _fiat(20000),
        },
      ],
    };

Map<String, dynamic> _walletJson() => {
      'id': 'wallet-1',
      'walletName': 'Cold storage',
      'addresses': ['bc1qexample'],
      'balance': 0.5,
      'connectedDate': '2026-01-01T00:00:00.000Z',
      'lastSynced': '2026-02-01T00:00:00.000Z',
      'transactions': const [],
      'icon': '0',
      'color': '#2E1065',
    };

PortfolioService _serviceWith(_DashboardAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return PortfolioService(dio);
}

PortfolioSummaryDto _cachedSummary() =>
    PortfolioSummaryDto.fromJson(_summaryJson());

PortfolioValueChartDto _cachedChart() =>
    PortfolioValueChartDto.fromJson(_chartJson());

List<BitcoinWalletDto> _cachedWallets() =>
    [BitcoinWalletDto.fromJson(_walletJson())];

void main() {
  test('restore emits the cached dashboard before any request', () async {
    final cache = _FakeCache()
      ..summary = _cachedSummary()
      ..chart = _cachedChart()
      ..wallets = _cachedWallets();
    final bloc = PortfolioBloc(_serviceWith(_DashboardAdapter()), cache);
    addTearDown(bloc.close);

    final states = <PortfolioState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const RestoreCachedPortfolio());
    await bloc.stream.firstWhere((state) => state is WalletsLoaded);
    await subscription.cancel();

    expect(states.whereType<PortfolioSummaryLoaded>(), hasLength(1));
    expect(states.whereType<PortfolioChartLoaded>(), hasLength(1));
    expect(states.whereType<WalletsLoaded>(), hasLength(1));
    expect(
      states.last,
      isA<WalletsLoaded>().having(
        (state) => state.wallets.single.walletName,
        'walletName',
        'Cold storage',
      ),
    );
  });

  test('chart-updated hub event reloads spots and yearly performance', () async {
    final adapter = _DashboardAdapter();
    final bloc = PortfolioBloc(_serviceWith(adapter));
    addTearDown(bloc.close);

    var loaded = 0;
    final first = Completer<void>();
    final second = Completer<void>();
    final states = <PortfolioChartLoaded>[];
    final subscription = bloc.stream.listen((state) {
      if (state is! PortfolioChartLoaded) return;
      states.add(state);
      loaded++;
      if (loaded == 1) first.complete();
      if (loaded == 2) second.complete();
    });
    addTearDown(subscription.cancel);

    bloc.add(const LoadPortfolioChart());
    await first.future;
    bloc.add(const PortfolioChartUpdatedFromHub());
    await second.future;

    expect(adapter.chartRequests, 2);
    final refreshed = states.last;
    expect(refreshed.spots.last.portfolioValue.amount, 30000);
    expect(refreshed.yearlyPerformance.single.fiatDelta, 9000);
  });

  test('successful loads write the snapshot back to the cache', () async {
    final cache = _FakeCache();
    final bloc = PortfolioBloc(_serviceWith(_DashboardAdapter()), cache);
    addTearDown(bloc.close);

    bloc.add(const LoadPortfolioSummary());
    bloc.add(const LoadPortfolioChart());
    bloc.add(const LoadConnectedWallets());

    await bloc.stream.firstWhere((state) => state is WalletsLoaded);
    await Future<void>.delayed(Duration.zero);

    expect(cache.savedSummary?.portfolioValue.amount, 25000);
    expect(cache.savedChart?.spots, hasLength(2));
    expect(cache.savedWallets?.single.walletName, 'Cold storage');
  });

  test('cached models survive a JSON round trip', () {
    final summary = _cachedSummary();
    final roundTrippedSummary =
        PortfolioSummaryDto.fromJson(jsonDecode(jsonEncode(summary.toJson())));
    expect(roundTrippedSummary, summary);

    final chart = _cachedChart();
    final roundTrippedChart = PortfolioValueChartDto.fromJson(
      jsonDecode(jsonEncode(chart.toJson())),
    );
    expect(roundTrippedChart.spots, hasLength(2));
    expect(roundTrippedChart.spots.last.portfolioValue.amount, 25000);
    expect(roundTrippedChart.fiatReturnOnInvestmentPercentage, 12.5);

    final transaction = BlockchainTransactionDto(
      amount: 0.1,
      transactionHash: 'tx-1',
      marketPrice: const FiatAmountDto(
        amount: 50000,
        fiatCurrency: FiatCurrency.euro,
      ),
      fiatValue: const FiatAmountDto(
        amount: 5000,
        fiatCurrency: FiatCurrency.euro,
      ),
      timestamp: DateTime.utc(2026, 1, 1),
      status: BlockchainTransactionStatus.confirmed,
      fromAddress: 'from',
      toAddress: 'to',
      networkFee: 0.0001,
      fiatFee: const FiatAmountDto(
        amount: 1,
        fiatCurrency: FiatCurrency.euro,
      ),
      note: 'note',
      transactionType: TransactionType.received,
      bitcoinWalletId: 'wallet-1',
    );
    final wallet = BitcoinWalletDto.fromJson({
      ..._walletJson(),
      'transactions': [transaction.toJson()],
      'totalTransactionCount': 1,
    });
    final roundTrippedWallet = BitcoinWalletDto.fromJson(
      jsonDecode(jsonEncode(wallet.toJson())),
    );
    expect(roundTrippedWallet.addresses, ['bc1qexample']);
    expect(roundTrippedWallet.totalTransactionCount, 1);
    expect(roundTrippedWallet.transactions.single.transactionHash, 'tx-1');
    expect(
      roundTrippedWallet.transactions.single.transactionType,
      TransactionType.received,
    );

    final exchange = ExchangeDto(
      id: 'exchange-1',
      cryptoExchangeId: CryptoExchangeId.kraken,
      name: 'Kraken',
      connectedSince: DateTime.utc(2026, 1, 1),
      lastSynced: DateTime.utc(2026, 1, 2),
      maskedApiKey: 'kr........51d',
    );
    final roundTrippedExchange =
        ExchangeDto.fromJson(jsonDecode(jsonEncode(exchange.toJson())));
    expect(roundTrippedExchange.cryptoExchangeId, CryptoExchangeId.kraken);
    expect(roundTrippedExchange.maskedApiKey, 'kr........51d');
  });

  test('chart spots serialize their fiat amount, not the object', () {
    final spot = ChartSpotDto(
      date: DateTime.utc(2026, 1, 1),
      portfolioValue: const FiatAmountDto(
        amount: 12.5,
        fiatCurrency: FiatCurrency.euro,
      ),
    );

    expect(spot.toJson()['portfolioValue'], isA<Map<String, dynamic>>());
  });
}
