import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:signalr_netcore/signalr_client.dart';

import '../../domain/portfolio/portfolio_summary_dto.dart';
import 'portfolio_event.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final PortfolioService _portfolioService;
  HubConnection? _summaryHubConnection;

  PortfolioBloc(this._portfolioService) : super(PortfolioInitial()) {
    on<LoadPortfolioSummary>(_onLoadPortfolioSummary);
    on<LoadPortfolioChart>(_onLoadPortfolioChart);
    on<LoadConnectedWallets>(_onLoadConnectedWallets);
    on<DisconnectWallet>(_onDisconnectWallet);
    on<ConnectWallet>(_onConnectWallet);
    on<ConnectToPortfolioSummaryHub>(_onConnectToPortfolioSummaryHub);
    on<PortfolioSummaryUpdatedFromHub>(_onPortfolioSummaryUpdatedFromHub);
    on<WalletsUpdatedFromHub>(_onWalletsUpdatedFromHub);
  }

  Future<void> _onLoadPortfolioSummary(
    LoadPortfolioSummary event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(PortfolioSummaryLoading());
    final summary = await _portfolioService.getPortfolioSummary();
    summary.fold(
      (result) => emit(PortfolioSummaryLoaded(portfolioSummary: result)),
      (error) => emit(PortfolioError(message: error)),
    );
  }

  Future<void> _onLoadPortfolioChart(
    LoadPortfolioChart event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(PortfolioChartLoading());
    final portfolioInfo = await _portfolioService.getPortfolioValueChart();
    portfolioInfo.fold(
      (result) => emit(
        PortfolioChartLoaded(
          spots: result.spots,
          portfolioValueInFiat: result.portfolioValueInFiat,
          fiatReturnOnInvestmentPercentage:
              result.fiatReturnOnInvestmentPercentage,
        ),
      ),
      (error) => emit(PortfolioError(message: error)),
    );
  }

  Future<void> _onLoadConnectedWallets(
    LoadConnectedWallets event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(WalletsLoading());
    final result = await _portfolioService.getConnectedWallets();
    result.fold(
      (wallets) => emit(WalletsLoaded(wallets)),
      (error) => emit(WalletsError(error)),
    );
  }

  Future<void> _onDisconnectWallet(
    DisconnectWallet event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(WalletsLoading());
    final result = await _portfolioService.disconnectWallet(event.walletId);
    result.fold(
      (_) => reloadPortfolio(),
      (error) => emit(WalletsError(error)),
    );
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
    );
    result.fold(
      (_) {
        // The backend imports wallet history through the outbox and emits
        // WalletsUpdated once it is persisted. Load the current list now; the
        // hub event refreshes it again when the import finishes.
        reloadPortfolio();
      },
      (error) => emit(WalletsError(error)),
    );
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
      ).replace(
        queryParameters: {
          'portfolioId': event.portfolioId,
        },
      ).toString();

      _summaryHubConnection = HubConnectionBuilder()
          .withUrl(
            hubUrl,
            options: HttpConnectionOptions(
              transport: HttpTransportType.WebSockets,
              skipNegotiation: true,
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
  }

  void _onWalletsUpdatedFromHub(
    WalletsUpdatedFromHub event,
    Emitter<PortfolioState> emit,
  ) {
    add(const LoadConnectedWallets());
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
