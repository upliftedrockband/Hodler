import 'package:equatable/equatable.dart';
import 'package:identity_demo/features/dashboard/domain/portfolio/chart_candle_dto.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';

abstract class PortfolioState extends Equatable {
  const PortfolioState();

  @override
  List<Object?> get props => [];
}

class PortfolioInitial extends PortfolioState {}

class PortfolioLoading extends PortfolioState {}

class PortfolioChartLoading extends PortfolioState {}

class PortfolioSummaryLoaded extends PortfolioState {
  final PortfolioSummaryDto portfolioSummary;

  const PortfolioSummaryLoaded({
    required this.portfolioSummary,
  });

  @override
  List<Object?> get props => [
        portfolioSummary,
      ];
}

class PortfolioChartLoaded extends PortfolioState {
  final List<ChartCandleDto> spots;

  const PortfolioChartLoaded({
    required this.spots,
  });

  @override
  List<Object?> get props => [
        spots,
      ];
}

class PortfolioError extends PortfolioState {
  final String message;

  const PortfolioError({required this.message});

  @override
  List<Object?> get props => [message];
}
