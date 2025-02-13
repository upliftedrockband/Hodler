import 'package:equatable/equatable.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';

abstract class PortfolioState extends Equatable {
  const PortfolioState();

  @override
  List<Object?> get props => [];
}

class PortfolioInitial extends PortfolioState {}

class PortfolioLoading extends PortfolioState {}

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

class PortfolioError extends PortfolioState {
  final String message;

  const PortfolioError({required this.message});

  @override
  List<Object?> get props => [message];
}
