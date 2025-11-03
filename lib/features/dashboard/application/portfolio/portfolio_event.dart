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

class ConnectWallet extends PortfolioEvent {
  final String walletAddress;
  final String name;
  final String emoji;
  final String color;

  const ConnectWallet(
    this.walletAddress,
    this.name,
    this.emoji,
    this.color,
  );

  @override
  List<Object?> get props => [walletAddress, name, emoji, color];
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
