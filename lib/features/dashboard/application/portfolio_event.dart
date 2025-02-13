import 'package:equatable/equatable.dart';

abstract class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

class LoadPortfolioSummary extends PortfolioEvent {
  final String userId;

  const LoadPortfolioSummary({required this.userId});

  @override
  List<Object?> get props => [userId];
}
