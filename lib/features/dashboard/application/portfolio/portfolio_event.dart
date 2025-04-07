import 'package:equatable/equatable.dart';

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
