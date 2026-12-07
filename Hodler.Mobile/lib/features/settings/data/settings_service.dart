import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../domain/change_display_currency_request.dart';
import '../domain/change_password_request.dart';
import '../domain/change_tax_exemption_period_request.dart';
import '../domain/profile_response.dart';
import '../domain/update_profile_request.dart';

class AccountSettings {
  final String displayCurrencyTicker;
  final int taxExemptionHoldingPeriod;
  final String email;
  final String displayName;
  final String? avatarBase64;
  final String? avatarContentType;
  final String language;
  final String theme;

  AccountSettings({
    required this.displayCurrencyTicker,
    required this.taxExemptionHoldingPeriod,
    required this.email,
    required this.displayName,
    this.avatarBase64,
    this.avatarContentType,
    this.language = 'en',
    this.theme = 'Dark',
  });

  factory AccountSettings.fromJson(Map<String, dynamic> json) {
    return AccountSettings(
      displayCurrencyTicker: json['displayCurrency']?['ticker'] as String? ?? 'USD',
      taxExemptionHoldingPeriod:
          json['portfolioTaxExemptionMinimumHoldingPeriod'] as int? ?? 1,
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      avatarBase64: json['avatarBase64'] as String?,
      avatarContentType: json['avatarContentType'] as String?,
      language: json['language'] as String? ?? 'en',
      theme: json['theme'] as String? ?? 'Dark',
    );
  }
}

class SettingsService {
  final Dio _dio;

  SettingsService(this._dio);

  Future<Either<AccountSettings, String>> getAccountSettings() async {
    try {
      final response = await _dio.get('/api/userSettings/accountSettings');
      if (response.statusCode == 200 && response.data is Map) {
        return Left(AccountSettings.fromJson(response.data as Map<String, dynamic>));
      }
      return const Right('failedToLoadAccountSettings');
    } on DioException catch (e) {
      return Right(e.response?.data?.toString() ?? 'failedToLoadAccountSettings');
    } catch (e) {
      return Right(e.toString());
    }
  }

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

  Future<Either<bool, String>> changeTaxExemptionPeriod(
      int newHoldingPeriodInYears) async {
    try {
      final request = ChangeTaxExemptionPeriodRequestContract(
        newTaxExemptionMinimumHoldingPeriod: newHoldingPeriodInYears,
      );
      final response = await _dio.post(
        '/api/portfolio/changeTaxExemptionPeriod',
        data: request.toJson(),
      );
      return Left(response.statusCode == 200);
    } on DioException catch (e) {
      return Right(
          e.response?.data?.toString() ?? 'failedToChangeTaxExemptionPeriod');
    } catch (e) {
      return Right(e.toString());
    }
  }

  Future<Either<Uint8List, String>> exportPortfolio({
    String? encryptionKey,
    String format = 'json',
    bool acknowledgePlaintext = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'format': format,
        'acknowledgePlaintext': acknowledgePlaintext,
      };
      if (encryptionKey != null) body['encryptionKey'] = encryptionKey;
      final response = await _dio.post(
        '/api/Portfolio/export',
        data: body,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;

        if (data is Uint8List) return Left(data);
        if (data is List<int>) return Left(Uint8List.fromList(data));

        final jsonString = data is String ? data : jsonEncode(data);
        return Left(Uint8List.fromList(utf8.encode(jsonString)));
      }

      return const Right('portfolioBackupError');
    } on DioException catch (e) {
      return Right(e.response?.data?.toString() ?? 'portfolioBackupError');
    } on Exception {
      return const Right('portfolioBackupError');
    }
  }

  Future<Either<bool, String>> importPortfolio(
    Uint8List fileBytes, {
    String? encryptionKey,
  }) async {
    try {
      final formData = FormData.fromMap({
        'portfolioBackup': MultipartFile.fromBytes(
          fileBytes,
          filename: 'portfolio-backup.json',
        ),
        if (encryptionKey != null && encryptionKey.isNotEmpty)
          'encryptionKey': encryptionKey,
      });

      final response = await _dio.post(
        '/api/Portfolio/import',
        data: formData,
      );

      if (response.statusCode == 200) {
        return const Left(true);
      }

      return const Right('portfolioRestoreError');
    } on DioException catch (e) {
      return Right(e.response?.data?.toString() ?? 'portfolioRestoreError');
    } on Exception {
      return const Right('portfolioRestoreError');
    }
  }

  Future<Either<ProfileResponse, String>> getProfile() async {
    try {
      final response = await _dio.get('/api/userSettings/profile');
      if (response.statusCode == 200 && response.data is Map) {
        return Left(
            ProfileResponse.fromJson(response.data as Map<String, dynamic>));
      }
      return const Right('failedToLoadProfile');
    } on DioException catch (e) {
      return Right(e.response?.data?.toString() ?? 'failedToLoadProfile');
    } catch (e) {
      return Right(e.toString());
    }
  }

  Future<Either<bool, String>> updateProfile(
      UpdateProfileRequestContract request) async {
    try {
      final response = await _dio.put(
        '/api/userSettings/profile',
        data: request.toJson(),
      );
      if (response.statusCode == 200) {
        return const Left(true);
      }
      return const Right('failedToUpdateProfile');
    } on DioException catch (e) {
      return Right(e.response?.data?.toString() ?? 'failedToUpdateProfile');
    } catch (e) {
      return Right(e.toString());
    }
  }

  Future<Either<bool, String>> changePassword(
      ChangePasswordRequestContract request) async {
    try {
      final response = await _dio.post(
        '/api/userSettings/changePassword',
        data: request.toJson(),
      );
      if (response.statusCode == 200) {
        return const Left(true);
      }
      return const Right('failedToChangePassword');
    } on DioException catch (e) {
      final message =
          e.response?.data?.toString() ?? 'failedToChangePassword';
      return Right(message);
    } catch (e) {
      return Right(e.toString());
    }
  }

  Future<Either<ProfileResponse, String>> uploadAvatar(
      Uint8List imageBytes, String fileName) async {
    try {
      final formData = FormData.fromMap({
        'avatar': MultipartFile.fromBytes(
          imageBytes,
          filename: fileName,
        ),
      });

      final response = await _dio.post(
        '/api/userSettings/avatar',
        data: formData,
      );

      if (response.statusCode == 200 && response.data is Map) {
        return Left(
            ProfileResponse.fromJson(response.data as Map<String, dynamic>));
      }
      return const Right('failedToUploadAvatar');
    } on DioException catch (e) {
      return Right(e.response?.data?.toString() ?? 'failedToUploadAvatar');
    } catch (e) {
      return Right(e.toString());
    }
  }

  Future<Either<bool, String>> changeLanguage(String languageCode) async {
    try {
      final response = await _dio.put(
        '/api/userSettings/language',
        data: {'language': languageCode},
      );
      return Left(response.statusCode == 200);
    } on DioException catch (e) {
      return Right(e.response?.data?.toString() ?? 'failedToChangeLanguage');
    } catch (e) {
      return Right(e.toString());
    }
  }

  Future<Either<bool, String>> changeTheme(ThemeMode theme) async {
    try {
      final name = switch (theme) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'System',
      };
      final response = await _dio.put(
        '/api/userSettings/theme',
        data: {'theme': name},
      );
      return Left(response.statusCode == 200);
    } on DioException catch (e) {
      return Right(e.response?.data?.toString() ?? 'failedToChangeTheme');
    } catch (e) {
      return Right(e.toString());
    }
  }
}
