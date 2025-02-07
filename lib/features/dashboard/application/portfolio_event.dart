import 'package:equatable/equatable.dart';

abstract class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

class LoadPortfolio extends PortfolioEvent {
  final String portfolioId;

  const LoadPortfolio({required this.portfolioId});

  @override
  List<Object?> get props => [portfolioId];
}
