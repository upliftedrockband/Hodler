class ChartCandleDto {
  final DateTime date;
  final double portfolioValue;

  ChartCandleDto({
    required this.date,
    required this.portfolioValue,
  });

  factory ChartCandleDto.fromJson(Map<String, dynamic> json) {
    return ChartCandleDto(
      date: DateTime.parse(json['date']),
      portfolioValue: double.parse(json['portfolioValue'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'portfolioValue': portfolioValue,
    };
  }

  static List<ChartCandleDto> generateTestData() {
    return [
      ChartCandleDto(
          date: DateTime.now().subtract(Duration(days: 1)),
          portfolioValue: 1000.0),
      ChartCandleDto(date: DateTime.now(), portfolioValue: 1050.0),
    ];
  }
}
