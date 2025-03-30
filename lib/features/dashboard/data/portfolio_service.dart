import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../environment.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';
import '../domain/portfolio/portfolio_value_chart_dto.dart';

class PortfolioService {
  final Dio _dio;

  PortfolioService(this._dio);

  Future<Either<PortfolioSummaryDto, String>> getPortfolioSummary() async {
    const errorMessage = 'Failed to load portfolio summary';

    try {
      final response = await _dio.get(
        '${Environment.apiUrl}/api/Portfolio/summary',
      );

      if (response.statusCode == 200) {
        return Left(PortfolioSummaryDto.fromJson(response.data));
      }

      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  Future<Either<PortfolioValueChartDto, String>>
      getPortfolioValueChart() async {
    const errorMessage = 'Failed to load portfolio chart';

    try {
      final response = await _dio.get(
        '${Environment.apiUrl}/api/Portfolio/valueChart',
      );

      if (response.statusCode == 200) {
        return Left(PortfolioValueChartDto.fromJson(response.data));
      }

      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }
}
