import 'dart:async';

import 'package:dio/dio.dart';

import '../../../environment.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';

class PortfolioService {
  final dio = Dio();

  FutureOr<PortfolioSummaryDto> getPortfolioSummary(String userId) async {
    await Future.delayed(const Duration(seconds: 2));
    return PortfolioSummaryDto.createTestPortfolioSummary();

    // TODO: Actually fetch data from the server
    final response = await dio.get(
      '${Environment.apiUrl}/portfolio/$userId/summary',
    );

    // TODO: Use dartz for error handling
    // if (response.statusCode != 200) {
    //   return
    // }

    return PortfolioSummaryDto.fromJson(response.data);
  }
}
