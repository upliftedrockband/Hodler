import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/data/portfolio_service.dart';

import 'portfolio_event.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final PortfolioService _portfolioService;

  PortfolioBloc(this._portfolioService) : super(PortfolioInitial()) {
    on<LoadPortfolioSummary>(_onLoadPortfolioSummary);
    on<LoadPortfolioChart>(_onLoadPortfolioChart);
    on<LoadConnectedWallets>(_onLoadConnectedWallets);
    on<DisconnectWallet>(_onDisconnectWallet);
    on<ConnectWallet>(_onConnectWallet);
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
      address: event.walletAddress,
      name: event.name,
      emoji: event.emoji,
      color: event.color,
    );
    result.fold(
      (_) => reloadPortfolio(),
      (error) => emit(WalletsError(error)),
    );
  }

  void reloadPortfolio() {
    add(LoadConnectedWallets());
    add(const LoadPortfolioChart());
    add(const LoadPortfolioSummary());
  }
}
