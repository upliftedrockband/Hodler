import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:identity_demo/features/dashboard/data/portfolio_service.dart';
import 'portfolio_event.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final PortfolioService _portfolioService;

  PortfolioBloc(this._portfolioService) : super(PortfolioInitial()) {
    on<LoadPortfolioSummary>(_onLoadPortfolioSummary);
    on<LoadPortfolioChart>(_onLoadPortfolioChart);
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
}
