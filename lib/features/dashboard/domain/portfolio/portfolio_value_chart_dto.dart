import 'package:hodler/core/models/fiat_amount_dto.dart';

import 'chart_spot_dto.dart';

class PortfolioValueChartDto {
  final List<ChartSpotDto> spots;
  final FiatAmountDto portfolioValueInFiat;
  final double fiatReturnOnInvestmentPercentage;

  PortfolioValueChartDto({
    required this.spots,
    required this.portfolioValueInFiat,
    required this.fiatReturnOnInvestmentPercentage,
  });

  factory PortfolioValueChartDto.fromJson(Map<String, dynamic> json) {
    return PortfolioValueChartDto(
      spots: (json['spots'] as List)
          .map((item) => ChartSpotDto.fromJson(item))
          .toList(),
      portfolioValueInFiat:
          FiatAmountDto.fromJson(json['portfolioValueInFiat']),
      fiatReturnOnInvestmentPercentage:
          json['fiatReturnOnInvestmentPercentage'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'spots': spots.map((spot) => spot.toJson()).toList(),
      'portfolioValueInFiat': portfolioValueInFiat.toJson(),
      'fiatReturnOnInvestmentPercentage': fiatReturnOnInvestmentPercentage,
    };
  }
}
