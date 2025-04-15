import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../settings/domain/add_api_key_request.dart';

class ExchangeService {
  final Dio _dio;

  ExchangeService(this._dio);

  Future<Either<String, void>> connectExchange(
    AddApiKeyRequestContract request,
  ) async {
    try {
      // TODO: Implement connecting to exchange
      await _dio.post('/usersettings/apiKey', data: request);
      return const Right(null);
    } catch (e) {
      return Left(e.toString());
    }
  }
}
