import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/features/transactions/domain/transaction_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_error_keys.dart';

import '../../dashboard/domain/portfolio/portfolio_transactions_dto.dart';

class TransactionService {
  final Dio _dio;

  TransactionService(this._dio);

  Future<Either<PortfolioTransactionsDto, String>>
  getPortfolioTransactions() async {
    const errorMessage = 'Failed to load portfolio transactions';
    try {
      final response = await _dio.get('/api/Portfolio/transactions');
      if (response.statusCode == 200) {
        return Left(PortfolioTransactionsDto.fromJson(response.data));
      }
      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  /// Exports the transaction ledger as a plain-text CSV report for use in
  /// other applications. CSV exports are not restorable backups.
  Future<Either<Uint8List, String>> exportTransactionsCsv() async {
    try {
      final response = await _dio.post(
        '/api/Portfolio/export',
        data: {'format': 'csv', 'acknowledgePlaintext': true},
        options: Options(responseType: ResponseType.bytes),
      );
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is Uint8List) return Left(data);
        if (data is List<int>) return Left(Uint8List.fromList(data));
      }
      return const Right(TransactionErrorKeys.exportFailed);
    } catch (_) {
      return const Right(TransactionErrorKeys.exportFailed);
    }
  }

  /// The market price of one bitcoin on [date] in [fiatCurrency], used to
  /// prefill the fiat amount when the transaction date changes.
  Future<Either<FiatAmountDto, String>> getBitcoinPriceAtDate({
    required DateTime date,
    required FiatCurrency fiatCurrency,
  }) async {
    const errorMessage = 'Failed to load bitcoin price';
    try {
      final response = await _dio.get(
        '/api/Portfolio/bitcoinPrice',
        queryParameters: {
          'date': _formatDate(date),
          'currency': fiatCurrency.value,
        },
      );
      if (response.statusCode == 200 && response.data is Map) {
        return Left(
          FiatAmountDto.fromJson(
            Map<String, dynamic>.from(response.data as Map),
          ),
        );
      }
      return Right(errorMessage);
    } on Exception {
      return Right(errorMessage);
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  Future<Either<bool, String>> addTransaction(
    AddTransactionRequestDto request,
  ) async {
    try {
      final response = await _dio.post(
        '/api/Portfolio/transactions',
        data: request.toJson(),
      );
      if (response.statusCode == 200) return const Left(true);
      return Right(_failureMessage(response));
    } on DioException catch (ex) {
      return Right(_saveFailureMessage(ex));
    } catch (_) {
      return const Right(TransactionErrorKeys.failed);
    }
  }

  Future<Either<bool, String>> updateTransaction(
    String transactionId,
    ModifyTransactionRequestDto request,
  ) async {
    try {
      final response = await _dio.post(
        '/api/Portfolio/transactions/$transactionId',
        data: request.toJson(),
      );
      if (response.statusCode == 200) return const Left(true);
      return Right(_failureMessage(response));
    } on DioException catch (ex) {
      return Right(_saveFailureMessage(ex));
    } catch (_) {
      return const Right(TransactionErrorKeys.failed);
    }
  }

  /// Turns a typed Dio failure into a message the form can explain.
  ///
  /// A timeout is deliberately distinct from a rejection: the server may still
  /// complete the write after the client gave up, so the UI must not claim the
  /// transaction failed outright.
  String _saveFailureMessage(DioException ex) {
    switch (ex.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.cancel:
        return TransactionErrorKeys.timedOut;
      case DioExceptionType.badResponse:
        return _failureMessage(ex.response);
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return TransactionErrorKeys.failed;
    }
  }

  String _failureMessage(Response<dynamic>? response) {
    final data = response?.data;
    // Server-side faults return a generic RFC 9110 problem document; keep only
    // validation details from 4xx responses, which are actionable for the user.
    final status = response?.statusCode ?? 0;
    if (status >= 400 && status < 500 && data is Map) {
      final title = data['title'] as String?;
      if (title != null && title.isNotEmpty) return title;
    }
    return TransactionErrorKeys.failed;
  }

  Future<Either<bool, String>> deleteTransaction(String transactionId) async {
    try {
      final response = await _dio.delete(
        '/api/Portfolio/transactions/$transactionId',
      );
      return Left(response.statusCode == 204);
    } catch (ex) {
      return Right(ex.toString());
    }
  }

  /// Updates only the note of a transaction. Wallet (on-chain) transactions can be
  /// annotated but their financial data is imported and must not be edited.
  Future<Either<bool, String>> updateTransactionNote(
    String transactionId,
    String? note,
  ) async {
    try {
      final response = await _dio.post(
        '/api/Portfolio/transactions/$transactionId/note',
        data: {'note': note},
      );
      return Left(response.statusCode == 200);
    } catch (ex) {
      return Right("Something went wrong while updating the transaction note");
    }
  }
}
