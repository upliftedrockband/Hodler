import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../domain/change_display_currency_request.dart';

class SettingsService {
  final Dio _dio;

  SettingsService(this._dio);

  Future<Either<bool, String>> changeDisplayCurrency(
      ChangeDisplayCurrencyRequestContract request) async {
    try {
      final response = await _dio.post(
        '/api/portfolio/changeDisplayCurrency',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        bool result;
        if (response.data is bool) {
          result = response.data as bool;
        } else if (response.data is Map && response.data.containsKey('data')) {
          result = response.data['data'] as bool;
        } else {
          return const Right('failedToChangeDisplayCurrency');
        }
        return Left(result);
      }

      return const Right('failedToChangeDisplayCurrency');
    } on DioException catch (e) {
      if (e.response != null) {
        return Right(
            e.response?.data?.toString() ?? 'failedToChangeDisplayCurrency');
      }
      return const Right('failedToChangeDisplayCurrency');
    } on Exception {
      return const Right('failedToChangeDisplayCurrency');
    }
  }
}
