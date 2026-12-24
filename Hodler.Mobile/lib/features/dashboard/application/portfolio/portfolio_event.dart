import 'package:equatable/equatable.dart';

import '../../domain/portfolio/portfolio_summary_dto.dart';

abstract class PortfolioEvent extends Equatable {
  const PortfolioEvent();
  @override
  List<Object?> get props => [];
}

/// Emits the last cached dashboard snapshot before the network requests run,
/// so a returning user never sees the loading skeleton for data that is
/// already on the device.
class RestoreCachedPortfolio extends PortfolioEvent {
  const RestoreCachedPortfolio();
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
  final String name;
  final String emoji;
  final String color;
  final bool treatTransactionsAsInvestments;

  /// The wallet brand's mark when a branded wallet is being connected, even
  /// when the chosen avatar is custom. Kept by the backend so the logo can be
  /// restored later.
  final String? brand;

  /// Every address the wallet shared, including change addresses. Manual entry
  /// sends a single-element list.
  final List<String> addresses;

  const ConnectWallet(
    this.addresses,
    this.name,
    this.emoji,
    this.color, {
    this.treatTransactionsAsInvestments = false,
    this.brand,
  });
  @override
  List<Object?> get props => [
        name,
        emoji,
        color,
        treatTransactionsAsInvestments,
        brand,
        addresses.join(','),
      ];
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

/// Renames a wallet and replaces its avatar; its addresses and history stay as
/// they are.
class UpdateWallet extends PortfolioEvent {
  final String walletId;
  final String name;
  final String icon;
  final String color;

  const UpdateWallet({
    required this.walletId,
    required this.name,
    required this.icon,
    required this.color,
  });

  @override
  List<Object?> get props => [walletId, name, icon, color];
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

class WalletsUpdatedFromHub extends PortfolioEvent {
  const WalletsUpdatedFromHub();
  @override
  List<Object?> get props => [];
}

/// The backend says a wallet whose transactions count as investments changed, so the value
/// chart and yearly performance must be fetched again.
class PortfolioChartUpdatedFromHub extends PortfolioEvent {
  const PortfolioChartUpdatedFromHub();
  @override
  List<Object?> get props => [];
}
