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
  final String? portfolioId;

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
    this.portfolioId,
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
        portfolioId,
      ];

  Map<String, dynamic> toJson() {
    return {
      'fiatNetInvested': fiatNetInvested.toJson(),
      'totalBitcoin': totalBitcoin,
      'currentBitcoinPrice': currentBitcoinPrice.toJson(),
      'portfolioValue': portfolioValue.toJson(),
      'fiatReturnOnInvestment': fiatReturnOnInvestment.toJson(),
      'fiatReturnOnInvestmentPercentage': fiatReturnOnInvestmentPercentage,
      'averageBitcoinPrice': averageBitcoinPrice.toJson(),
      'taxFreeFiatReturnOnInvestment': taxFreeFiatReturnOnInvestment.toJson(),
      'taxFreeFiatReturnOnInvestmentPercentage':
          taxFreeFiatReturnOnInvestmentPercentage,
      'portfolioId': portfolioId,
    };
  }

  static PortfolioSummaryDto createTestPortfolioSummary() {
    final fiatNetInvested =
        FiatAmountDto(amount: 232349.7823, fiatCurrency: FiatCurrency.euro);
    final currentBitcoinPrice =
        FiatAmountDto(amount: 823498.3425, fiatCurrency: FiatCurrency.euro);
    final portfolioValue =
        FiatAmountDto(amount: 982434.234, fiatCurrency: FiatCurrency.euro);
    final fiatReturnOnInvestment = FiatAmountDto(
        amount: 523434.234 - 234234.7823, fiatCurrency: FiatCurrency.euro);
    final averageBitcoinPrice =
        FiatAmountDto(amount: 84848.5235, fiatCurrency: FiatCurrency.euro);
    final taxFreeFiatReturnOnInvestment =
        FiatAmountDto(amount: 144245.523, fiatCurrency: FiatCurrency.euro);
    return PortfolioSummaryDto(
      fiatNetInvested: fiatNetInvested,
      totalBitcoin: 0.3892323462,
      currentBitcoinPrice: currentBitcoinPrice,
      portfolioValue: portfolioValue,
      fiatReturnOnInvestment: fiatReturnOnInvestment,
      fiatReturnOnInvestmentPercentage: 4124.9223,
      averageBitcoinPrice: averageBitcoinPrice,
      taxFreeFiatReturnOnInvestment: taxFreeFiatReturnOnInvestment,
      taxFreeFiatReturnOnInvestmentPercentage: 23.768,
    );
  }

  factory PortfolioSummaryDto.fromJson(Map<String, dynamic> json) {
    final portfolioId = json['portfolioId']?.toString();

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
      portfolioId: portfolioId != null && portfolioId != '00000000-0000-0000-0000-000000000000'
          ? portfolioId
          : null,
    );
  }
}
