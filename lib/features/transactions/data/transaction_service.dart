import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../domain/transaction_dto.dart';

class ExchangeService {
  final Dio _dio;

  ExchangeService(this._dio);

  Future<Either<String, List<TransactionDto>>> getConnectedExchanges() async {
    try {
      // TODO IMPLEMENT

      final response = await _dio.get('/portfolio/connectedExchanges');
      return Right((response.data as List)
          .map((json) => TransactionDto.fromJson(json))
          .toList());
    } catch (e) {
      return Left(e.toString());
    }
  }
}
