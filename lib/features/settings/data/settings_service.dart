import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../environment.dart';
import '../domain/change_display_currency_request.dart';

class SettingsService {
  final Dio _dio;

  SettingsService(this._dio);

  Future<Either<bool, String>> changeDisplayCurrency(
      ChangeDisplayCurrencyRequestContract request) async {
    const errorMessage = 'Failed to change display currency';

    try {
      final response = await _dio.post(
        '${Environment.apiUrl}/api/portfolios/changeDisplayCurrency',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        // API returns a boolean indicating if the currency was changed
        final result = response.data as bool;
        return Left(result);
      }

      return const Right(errorMessage);
    } on DioException catch (e) {
      debugPrint('Error changing display currency: $e');
      if (e.response != null) {
        return Right(e.response?.data?.toString() ?? errorMessage);
      }
      return const Right(errorMessage);
    } on Exception catch (e) {
      debugPrint('Error changing display currency: $e');
      return const Right(errorMessage);
    }
  }
}
