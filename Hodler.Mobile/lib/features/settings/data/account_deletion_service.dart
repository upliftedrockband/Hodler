import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

/// Stable error keys for account deletion. A plain-text reason from the API
/// (for example "You are the last administrator…") is returned as-is instead.
class AccountDeletionErrorKeys {
  const AccountDeletionErrorKeys._();

  static const invalidCredentials = 'deleteAccountInvalidCredentials';
  static const failed = 'deleteAccountFailed';
  static const tooManyAttempts = 'twoFactorTooManyAttempts';
}

/// Permanently deletes the signed-in account (`DELETE /api/UserSettings/account`).
///
/// Follows the repo convention: dartz `Either` with **Left = success** and
/// **Right = an error key or the server's plain-text message**.
class AccountDeletionService {
  AccountDeletionService(this._dio);

  final Dio _dio;

  static const String accountPath = '/api/UserSettings/account';

  Future<Either<bool, String>> deleteAccount({
    required String password,
    String? twoFactorCode,
  }) async {
    final code = twoFactorCode?.trim();
    try {
      await _dio.delete(
        accountPath,
        data: {
          'password': password,
          if (code != null && code.isNotEmpty) 'twoFactorCode': code,
        },
      );
      return const Left(true);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401) {
        return const Right(AccountDeletionErrorKeys.invalidCredentials);
      }
      if (status == 429) {
        return const Right(AccountDeletionErrorKeys.tooManyAttempts);
      }
      final body = error.response?.data;
      if (status == 400 && body is String && body.trim().isNotEmpty) {
        return Right(body.trim());
      }
      return const Right(AccountDeletionErrorKeys.failed);
    } catch (_) {
      return const Right(AccountDeletionErrorKeys.failed);
    }
  }
}
