import 'package:equatable/equatable.dart';
import '../../../../core/models/fiat_amount_dto.dart';
import '../../../../core/models/fiat_currency.dart';

class PortfolioSummaryDto extends Equatable {
  final FiatAmountDto fiatNetInvested;
  final double totalBitcoin;
  final FiatAmountDto currentBitcoinPrice;
  final FiatAmountDto portfolioValue;
  final FiatAmountDto fiatReturnOnInvestment;
  final double fiatReturnOnInvestmentPercentage;
  final FiatAmountDto averageBitcoinPrice;
  final FiatAmountDto taxFreeFiatReturnOnInvestment;
  final double taxFreeFiatReturnOnInvestmentPercentage;

  const PortfolioSummaryDto({
    required this.fiatNetInvested,
    required this.totalBitcoin,
    required this.currentBitcoinPrice,
    required this.portfolioValue,
    required this.fiatReturnOnInvestment,
    required this.fiatReturnOnInvestmentPercentage,
    required this.averageBitcoinPrice,
    required this.taxFreeFiatReturnOnInvestment,
    required this.taxFreeFiatReturnOnInvestmentPercentage,
  });

  @override
  List<Object?> get props => [
        fiatNetInvested,
        totalBitcoin,
        currentBitcoinPrice,
        portfolioValue,
        fiatReturnOnInvestment,
        fiatReturnOnInvestmentPercentage,
        averageBitcoinPrice,
        taxFreeFiatReturnOnInvestment,
        taxFreeFiatReturnOnInvestmentPercentage,
      ];

  static PortfolioSummaryDto createTestPortfolioSummary() {
    final fiatNetInvested =
        FiatAmountDto(amount: 10000.0, fiatCurrency: FiatCurrency.euro);
    final currentBitcoinPrice =
        FiatAmountDto(amount: 50000.0, fiatCurrency: FiatCurrency.euro);
    final portfolioValue =
        FiatAmountDto(amount: 15000.0, fiatCurrency: FiatCurrency.euro);
    final fiatReturnOnInvestment =
        FiatAmountDto(amount: 5000.0, fiatCurrency: FiatCurrency.euro);
    final averageBitcoinPrice =
        FiatAmountDto(amount: 45000.0, fiatCurrency: FiatCurrency.euro);
    final taxFreeFiatReturnOnInvestment =
        FiatAmountDto(amount: 4000.0, fiatCurrency: FiatCurrency.euro);

    return PortfolioSummaryDto(
      fiatNetInvested: fiatNetInvested,
      totalBitcoin: 0.3,
      currentBitcoinPrice: currentBitcoinPrice,
      portfolioValue: portfolioValue,
      fiatReturnOnInvestment: fiatReturnOnInvestment,
      fiatReturnOnInvestmentPercentage: 50.0,
      averageBitcoinPrice: averageBitcoinPrice,
      taxFreeFiatReturnOnInvestment: taxFreeFiatReturnOnInvestment,
      taxFreeFiatReturnOnInvestmentPercentage: 40.0,
    );
  }

  factory PortfolioSummaryDto.fromJson(Map<String, dynamic> json) {
    return PortfolioSummaryDto(
      fiatNetInvested: FiatAmountDto.fromJson(json['fiatNetInvested']),
      totalBitcoin: json['totalBitcoin'].toDouble(),
      currentBitcoinPrice: FiatAmountDto.fromJson(json['currentBitcoinPrice']),
      portfolioValue: FiatAmountDto.fromJson(json['portfolioValue']),
      fiatReturnOnInvestment:
          FiatAmountDto.fromJson(json['fiatReturnOnInvestment']),
      fiatReturnOnInvestmentPercentage:
          json['fiatReturnOnInvestmentPercentage'].toDouble(),
      averageBitcoinPrice: FiatAmountDto.fromJson(json['averageBitcoinPrice']),
      taxFreeFiatReturnOnInvestment:
          FiatAmountDto.fromJson(json['taxFreeFiatReturnOnInvestment']),
      taxFreeFiatReturnOnInvestmentPercentage:
          json['taxFreeFiatReturnOnInvestmentPercentage'].toDouble(),
    );
  }
}
