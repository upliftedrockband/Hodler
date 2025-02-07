import 'package:equatable/equatable.dart';
import '../domain/portfolio/portfolio_info_dto.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';

abstract class PortfolioState extends Equatable {
  const PortfolioState();

  @override
  List<Object?> get props => [];
}

class PortfolioInitial extends PortfolioState {}

class PortfolioLoading extends PortfolioState {}

class PortfolioLoaded extends PortfolioState {
  final PortfolioSummaryDto portfolioSummary;
  final PortfolioInfoDto portfolioInfo;

  const PortfolioLoaded({
    required this.portfolioSummary,
    required this.portfolioInfo,
  });

  @override
  List<Object?> get props => [portfolioSummary, portfolioInfo];
}

class PortfolioError extends PortfolioState {
  final String message;

  const PortfolioError({required this.message});

  @override
  List<Object?> get props => [message];
}
