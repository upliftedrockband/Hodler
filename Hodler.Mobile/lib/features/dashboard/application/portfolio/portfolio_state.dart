import 'package:equatable/equatable.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/yearly_performance_dto.dart';

import '../../domain/portfolio/bitcoin_wallet_dto.dart';
import '../../domain/portfolio/portfolio_summary_dto.dart';

abstract class PortfolioState extends Equatable {
  const PortfolioState();

  @override
  List<Object?> get props => [];
}

class PortfolioInitial extends PortfolioState {}

class PortfolioSummaryLoading extends PortfolioState {}

class PortfolioChartLoading extends PortfolioState {}

class PortfolioSummaryLoaded extends PortfolioState {
  final PortfolioSummaryDto portfolioSummary;

  /// True when the snapshot came from the on-device cache rather than the
  /// API. The dashboard must not open the live-price hub for stale data; it
  /// waits for the fresh summary instead.
  final bool fromCache;

  const PortfolioSummaryLoaded({
    required this.portfolioSummary,
    this.fromCache = false,
  });

  @override
  List<Object?> get props => [portfolioSummary, fromCache];
}

class PortfolioChartLoaded extends PortfolioState {
  final List<ChartSpotDto> spots;
  final FiatAmountDto portfolioValueInFiat;
  final double fiatReturnOnInvestmentPercentage;
  final List<YearlyPerformanceDto> yearlyPerformance;

  const PortfolioChartLoaded({
    required this.spots,
    required this.portfolioValueInFiat,
    required this.fiatReturnOnInvestmentPercentage,
    this.yearlyPerformance = const [],
  });

  @override
  List<Object?> get props => [
    spots,
    portfolioValueInFiat,
    fiatReturnOnInvestmentPercentage,
    yearlyPerformance,
  ];
}

class PortfolioError extends PortfolioState {
  final String message;

  const PortfolioError({required this.message});

  @override
  List<Object?> get props => [message];
}

class WalletsLoading extends PortfolioState {}

class WalletsLoaded extends PortfolioState {
  final List<BitcoinWalletDto> wallets;

  const WalletsLoaded(this.wallets);

  @override
  List<Object?> get props => [wallets];
}

class WalletsError extends PortfolioState {
  final String message;

  const WalletsError(this.message);

  @override
  List<Object?> get props => [message];
}
