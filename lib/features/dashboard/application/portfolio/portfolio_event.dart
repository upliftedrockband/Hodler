import 'package:equatable/equatable.dart';

import '../../domain/portfolio/portfolio_summary_dto.dart';

abstract class PortfolioEvent extends Equatable {
  const PortfolioEvent();
  @override
  List<Object?> get props => [];
}

class LoadPortfolioSummary extends PortfolioEvent {
  const LoadPortfolioSummary();
  @override
  List<Object?> get props => [];
}

class LoadPortfolioChart extends PortfolioEvent {
  const LoadPortfolioChart();
  @override
  List<Object?> get props => [];
}

class ConnectWallet extends PortfolioEvent {
  final String walletAddress;
  final String name;
  final String emoji;
  final String color;
  final bool treatTransactionsAsInvestments;
  const ConnectWallet(
    this.walletAddress,
    this.name,
    this.emoji,
    this.color, [
    this.treatTransactionsAsInvestments = false,
  ]);
  @override
  List<Object?> get props =>
      [walletAddress, name, emoji, color, treatTransactionsAsInvestments];
}

class LoadConnectedWallets extends PortfolioEvent {
  const LoadConnectedWallets();
}

class DisconnectWallet extends PortfolioEvent {
  final String walletId;
  const DisconnectWallet(this.walletId);
  @override
  List<Object?> get props => [walletId];
}

class ConnectToPortfolioSummaryHub extends PortfolioEvent {
  final String portfolioId;
  const ConnectToPortfolioSummaryHub({required this.portfolioId});
  @override
  List<Object?> get props => [portfolioId];
}

class PortfolioSummaryUpdatedFromHub extends PortfolioEvent {
  final PortfolioSummaryDto portfolioSummary;
  const PortfolioSummaryUpdatedFromHub({required this.portfolioSummary});
  @override
  List<Object?> get props => [portfolioSummary];
}
