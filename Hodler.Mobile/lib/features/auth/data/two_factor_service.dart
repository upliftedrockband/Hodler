import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';

class TwoFactorErrorKeys {
  static const invalidCode = 'twoFactorInvalidCode';
  static const invalidPassword = 'twoFactorInvalidPassword';
  static const challengeExpired = 'twoFactorChallengeExpired';
  static const tooManyAttempts = 'twoFactorTooManyAttempts';
  static const setupFailed = 'twoFactorSetupFailed';
  static const enableFailed = 'twoFactorEnableFailed';
  static const disableFailed = 'twoFactorDisableFailed';
  static const recoveryCodesFailed = 'twoFactorRecoveryCodesFailed';
  static const generic = 'genericErrorMessage';
}

/// TOTP-based two-factor authentication API client.
///
/// Follows the repo convention: dartz `Either` with **Left = success** and
/// **Right = an l10n error key**.
class TwoFactorService {
  TwoFactorService(this._dio);

  final Dio _dio;

  Future<Either<IssuedTokens, String>> verifyCode({
    required String token,
    required String code,
    required TwoFactorMethod method,
  }) async {
    try {
      final response = await _dio.post(
        '/api/Auth/2fa/verify',
        data: {
          'twoFactorToken': token,
          'code': code,
          'method': method.wireValue,
        },
      );
      final data = response.data;
      final accessToken = twoFactorReadString(data, const [
        'accessToken',
        'AccessToken',
      ]);
      if (accessToken == null) {
        return const Right(TwoFactorErrorKeys.challengeExpired);
      }
      return Left(
        IssuedTokens(
          accessToken: accessToken,
          refreshToken: twoFactorReadString(data, const [
            'refreshToken',
            'RefreshToken',
          ]),
        ),
      );
    } on DioException catch (error) {
      return Right(_mapError(error, fallback: TwoFactorErrorKeys.invalidCode));
    } catch (_) {
      return const Right(TwoFactorErrorKeys.generic);
    }
  }

  Future<Either<TwoFactorStatus, String>> getStatus() async {
    try {
      final response = await _dio.get('/api/Auth/2fa');
      final data = response.data;
      final enabled =
          twoFactorReadBool(data, const ['totpEnabled', 'TotpEnabled']) ??
          false;
      return Left(
        TwoFactorStatus(
          totpEnabled: enabled,
          recoveryCodesRemaining:
              twoFactorReadInt(data, const [
                'recoveryCodesRemaining',
                'RecoveryCodesRemaining',
              ]) ??
              0,
          methods: enabled ? twoFactorReadMethods(data) : const [],
        ),
      );
    } on DioException catch (error) {
      return Right(_mapError(error, fallback: TwoFactorErrorKeys.generic));
    } catch (_) {
      return const Right(TwoFactorErrorKeys.generic);
    }
  }

  Future<Either<TwoFactorSetup, String>> startTotpSetup() async {
    try {
      final response = await _dio.post('/api/Auth/2fa/totp/setup');
      final data = response.data;
      final sharedKey = twoFactorReadString(data, const [
        'sharedKey',
        'SharedKey',
      ]);
      final authenticatorUri = twoFactorReadString(data, const [
        'authenticatorUri',
        'AuthenticatorUri',
      ]);
      if (sharedKey == null || authenticatorUri == null) {
        return const Right(TwoFactorErrorKeys.setupFailed);
      }
      return Left(
        TwoFactorSetup(
          sharedKey: sharedKey,
          authenticatorUri: authenticatorUri,
        ),
      );
    } on DioException catch (error) {
      return Right(_mapError(error, fallback: TwoFactorErrorKeys.setupFailed));
    } catch (_) {
      return const Right(TwoFactorErrorKeys.setupFailed);
    }
  }

  Future<Either<List<String>, String>> enableTotp(String code) async {
    try {
      final response = await _dio.post(
        '/api/Auth/2fa/totp/enable',
        data: {'code': code},
      );
      return Left(_recoveryCodes(response.data));
    } on DioException catch (error) {
      return Right(_mapError(error, fallback: TwoFactorErrorKeys.enableFailed));
    } catch (_) {
      return const Right(TwoFactorErrorKeys.enableFailed);
    }
  }

  Future<Either<bool, String>> disable({
    required String password,
    required String code,
  }) async {
    try {
      await _dio.post(
        '/api/Auth/2fa/disable',
        data: {'password': password, 'code': code},
      );
      return const Left(true);
    } on DioException catch (error) {
      return Right(
        _mapError(error, fallback: TwoFactorErrorKeys.disableFailed),
      );
    } catch (_) {
      return const Right(TwoFactorErrorKeys.disableFailed);
    }
  }

  Future<Either<List<String>, String>> regenerateRecoveryCodes(
    String code,
  ) async {
    try {
      final response = await _dio.post(
        '/api/Auth/2fa/recovery-codes',
        data: {'code': code},
      );
      return Left(_recoveryCodes(response.data));
    } on DioException catch (error) {
      return Right(
        _mapError(error, fallback: TwoFactorErrorKeys.recoveryCodesFailed),
      );
    } catch (_) {
      return const Right(TwoFactorErrorKeys.recoveryCodesFailed);
    }
  }

  List<String> _recoveryCodes(dynamic data) =>
      twoFactorReadStringList(data, const ['recoveryCodes', 'RecoveryCodes']);

  String _mapError(DioException error, {required String fallback}) {
    final status = error.response?.statusCode;
    if (status == 429) {
      return TwoFactorErrorKeys.tooManyAttempts;
    }
    if (status == 401) {
      final data = error.response?.data;
      if (data is String) {
        final lower = data.toLowerCase();
        if (lower.contains('expired')) {
          return TwoFactorErrorKeys.challengeExpired;
        }
        if (lower.contains('password')) {
          return TwoFactorErrorKeys.invalidPassword;
        }
      }
      return TwoFactorErrorKeys.invalidCode;
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return TwoFactorErrorKeys.generic;
    }
    return fallback;
  }
}
