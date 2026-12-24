import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/data/portfolio_cache_service.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../../domain/portfolio/bitcoin_wallet_dto.dart';
import '../../domain/portfolio/portfolio_summary_dto.dart';
import '../../domain/portfolio/portfolio_value_chart_dto.dart';
import 'portfolio_event.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final PortfolioService _portfolioService;
  final PortfolioCacheService? _cacheService;
  HubConnection? _summaryHubConnection;
  DateTime? _lastSummaryCacheWrite;

  PortfolioBloc(this._portfolioService, [this._cacheService])
    : super(PortfolioInitial()) {
    on<RestoreCachedPortfolio>(_onRestoreCachedPortfolio);
    on<LoadPortfolioSummary>(_onLoadPortfolioSummary);
    on<LoadPortfolioChart>(_onLoadPortfolioChart);
    on<LoadConnectedWallets>(_onLoadConnectedWallets);
    on<DisconnectWallet>(_onDisconnectWallet);
    on<UpdateWallet>(_onUpdateWallet);
    on<ConnectWallet>(_onConnectWallet);
    on<ConnectToPortfolioSummaryHub>(_onConnectToPortfolioSummaryHub);
    on<PortfolioSummaryUpdatedFromHub>(_onPortfolioSummaryUpdatedFromHub);
    on<WalletsUpdatedFromHub>(_onWalletsUpdatedFromHub);
    on<PortfolioChartUpdatedFromHub>(_onPortfolioChartUpdatedFromHub);
  }

  /// The latest summary, when one has been loaded.
  ///
  /// Surfaces that only need the live price or the display currency (the
  /// donation dialog) read this instead of matching every portfolio state.
  PortfolioSummaryDto? get summary => switch (state) {
    PortfolioSummaryLoaded(:final portfolioSummary) => portfolioSummary,
    _ => null,
  };

  Future<void> _onRestoreCachedPortfolio(
    RestoreCachedPortfolio event,
    Emitter<PortfolioState> emit,
  ) async {
    final cache = _cacheService;
    if (cache == null) return;

    final results = await Future.wait([
      cache.getSummary(),
      cache.getChart(),
      cache.getWallets(),
    ]);
    if (isClosed) return;

    final summary = results[0] as PortfolioSummaryDto?;
    if (summary != null) {
      emit(PortfolioSummaryLoaded(portfolioSummary: summary, fromCache: true));
    }
    final chart = results[1] as PortfolioValueChartDto?;
    if (chart != null) {
      emit(
        PortfolioChartLoaded(
          spots: chart.spots,
          portfolioValueInFiat: chart.portfolioValueInFiat,
          fiatReturnOnInvestmentPercentage:
              chart.fiatReturnOnInvestmentPercentage,
          yearlyPerformance: chart.yearlyPerformance,
        ),
      );
    }
    final wallets = results[2] as List<BitcoinWalletDto>?;
    if (wallets != null) {
      emit(WalletsLoaded(wallets));
    }
  }

  Future<void> _onLoadPortfolioSummary(
    LoadPortfolioSummary event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(PortfolioSummaryLoading());
    final summary = await _portfolioService.getPortfolioSummary();
    summary.fold((result) {
      emit(PortfolioSummaryLoaded(portfolioSummary: result));
      _cacheSummary(result);
    }, (error) => emit(PortfolioError(message: error)));
  }

  Future<void> _onLoadPortfolioChart(
    LoadPortfolioChart event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(PortfolioChartLoading());
    final portfolioInfo = await _portfolioService.getPortfolioValueChart();
    portfolioInfo.fold((result) {
      emit(
        PortfolioChartLoaded(
          spots: result.spots,
          portfolioValueInFiat: result.portfolioValueInFiat,
          fiatReturnOnInvestmentPercentage:
              result.fiatReturnOnInvestmentPercentage,
          yearlyPerformance: result.yearlyPerformance,
        ),
      );
      unawaited(_cacheService?.saveChart(result));
    }, (error) => emit(PortfolioError(message: error)));
  }

  Future<void> _onLoadConnectedWallets(
    LoadConnectedWallets event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(WalletsLoading());
    final result = await _portfolioService.getConnectedWallets();
    result.fold((wallets) {
      emit(WalletsLoaded(wallets));
      unawaited(_cacheService?.saveWallets(wallets));
    }, (error) => emit(WalletsError(error)));
  }

  /// Live summary updates arrive with every price tick; persist at most one
  /// snapshot every 30 seconds so the cache stays fresh without hammering
  /// secure storage.
  void _cacheSummary(PortfolioSummaryDto summary) {
    final cache = _cacheService;
    if (cache == null) return;
    final now = DateTime.now();
    final last = _lastSummaryCacheWrite;
    if (last != null && now.difference(last) < const Duration(seconds: 30)) {
      return;
    }
    _lastSummaryCacheWrite = now;
    unawaited(cache.saveSummary(summary));
  }

  Future<void> _onDisconnectWallet(
    DisconnectWallet event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(WalletsLoading());
    final result = await _portfolioService.disconnectWallet(event.walletId);
    result.fold((_) => reloadPortfolio(), (error) => emit(WalletsError(error)));
  }

  Future<void> _onUpdateWallet(
    UpdateWallet event,
    Emitter<PortfolioState> emit,
  ) async {
    final result = await _portfolioService.updateWallet(
      walletId: event.walletId,
      name: event.name,
      icon: event.icon,
      color: event.color,
    );
    result.fold((_) {
      // A rename and avatar change only affect the wallet list; the summary and
      // chart figures are untouched.
      add(const LoadConnectedWallets());
    }, (error) => emit(WalletsError(error)));
  }

  Future<void> _onConnectWallet(
    ConnectWallet event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(WalletsLoading());
    final result = await _portfolioService.connectWallet(
      addresses: event.addresses,
      name: event.name,
      emoji: event.emoji,
      color: event.color,
      treatTransactionsAsInvestments: event.treatTransactionsAsInvestments,
      brand: event.brand,
    );
    result.fold((_) {
      // The backend imports wallet history through the outbox and emits
      // WalletsUpdated once it is persisted. Load the current list now; the
      // hub event refreshes it again when the import finishes.
      reloadPortfolio();
    }, (error) => emit(WalletsError(error)));
  }

  Future<void> _onConnectToPortfolioSummaryHub(
    ConnectToPortfolioSummaryHub event,
    Emitter<PortfolioState> emit,
  ) async {
    await _summaryHubConnection?.stop();
    try {
      final serverUri = getIt<Dio>().options.baseUrl;
      final hubUrl = Uri.parse(
        ServerBloc.buildHubUrl(serverUri, 'hub/trackPortfolioSummary'),
      ).replace(queryParameters: {'portfolioId': event.portfolioId}).toString();

      _summaryHubConnection = HubConnectionBuilder()
          .withUrl(
            hubUrl,
            options: HttpConnectionOptions(
              transport: HttpTransportType.WebSockets,
              skipNegotiation: true,
              accessTokenFactory: () async =>
                  await getIt<TokenStorageService>().getAccessToken() ?? '',
            ),
          )
          .build();

      _summaryHubConnection!.on('PortfolioSummaryUpdated', (arguments) {
        final data = arguments?.first as Map<String, dynamic>;
        final summary = PortfolioSummaryDto.fromJson(data);
        add(PortfolioSummaryUpdatedFromHub(portfolioSummary: summary));
      });

      _summaryHubConnection!.on('WalletsUpdated', (_) {
        add(const WalletsUpdatedFromHub());
      });

      _summaryHubConnection!.on('PortfolioChartUpdated', (_) {
        add(const PortfolioChartUpdatedFromHub());
      });

      await _summaryHubConnection!.start();
    } catch (_) {
      _summaryHubConnection = null;
    }
  }

  void _onPortfolioSummaryUpdatedFromHub(
    PortfolioSummaryUpdatedFromHub event,
    Emitter<PortfolioState> emit,
  ) {
    emit(PortfolioSummaryLoaded(portfolioSummary: event.portfolioSummary));
    _cacheSummary(event.portfolioSummary);
  }

  void _onWalletsUpdatedFromHub(
    WalletsUpdatedFromHub event,
    Emitter<PortfolioState> emit,
  ) {
    add(const LoadConnectedWallets());
  }

  void _onPortfolioChartUpdatedFromHub(
    PortfolioChartUpdatedFromHub event,
    Emitter<PortfolioState> emit,
  ) {
    add(const LoadPortfolioChart());
  }

  void reloadPortfolio() {
    add(LoadConnectedWallets());
    add(const LoadPortfolioChart());
    add(const LoadPortfolioSummary());
  }

  @override
  Future<void> close() {
    _summaryHubConnection?.stop();
    return super.close();
  }
}
