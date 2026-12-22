import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:hodler/features/admin/domain/admin_user.dart';

/// Stable error keys for the administration endpoints. A plain-text reason
/// from a 400 response (for example "Address already in use") is returned
/// verbatim instead, because the server's explanation is more useful than a
/// generic message.
class AdminErrorKeys {
  const AdminErrorKeys._();

  static const forbidden = 'adminForbidden';
  static const loadUsersFailed = 'adminLoadUsersFailed';
  static const actionFailed = 'adminActionFailed';
  static const loadSettingsFailed = 'adminLoadSettingsFailed';
  static const saveSettingsFailed = 'adminSaveSettingsFailed';

  static const all = {
    forbidden,
    loadUsersFailed,
    actionFailed,
    loadSettingsFailed,
    saveSettingsFailed,
  };
}

/// Client for the administrator-only `/api/Admin` routes.
///
/// Follows the repo convention: dartz `Either` with **Left = success** and
/// **Right = an [AdminErrorKeys] value or the server's plain-text message**.
class AdminService {
  AdminService(this._dio);

  final Dio _dio;

  static const String usersPath = '/api/Admin/users';
  static const String settingsPath = '/api/Admin/settings';

  static String userPath(String id) => '$usersPath/${Uri.encodeComponent(id)}';

  Future<Either<List<AdminUser>, String>> listUsers() async {
    try {
      final response = await _dio.get(usersPath);
      final data = response.data;
      if (data is! List) return const Right(AdminErrorKeys.loadUsersFailed);
      final users = data
          .whereType<Map>()
          .map((item) => AdminUser.fromJson(Map<String, dynamic>.from(item)))
          .whereType<AdminUser>()
          .toList(growable: false);
      return Left(users);
    } on DioException catch (error) {
      return Right(_mapError(error, AdminErrorKeys.loadUsersFailed));
    } catch (_) {
      return const Right(AdminErrorKeys.loadUsersFailed);
    }
  }

  Future<Either<CreatedAdminUser, String>> createUser({
    required String email,
    required bool isAdmin,
  }) async {
    try {
      final response = await _dio.post(
        usersPath,
        data: {'email': email.trim(), 'isAdmin': isAdmin},
      );
      final data = response.data;
      final created = data is Map
          ? CreatedAdminUser.fromJson(Map<String, dynamic>.from(data))
          : null;
      if (created == null) return const Right(AdminErrorKeys.actionFailed);
      return Left(created);
    } on DioException catch (error) {
      return Right(_mapError(error, AdminErrorKeys.actionFailed));
    } catch (_) {
      return const Right(AdminErrorKeys.actionFailed);
    }
  }

  /// Issues a new temporary password; the user must replace it at the next
  /// sign-in.
  Future<Either<String, String>> resetPassword(String userId) async {
    try {
      final response = await _dio.post('${userPath(userId)}/password');
      final data = response.data;
      final password = data is Map ? data['temporaryPassword'] : null;
      if (password is! String || password.isEmpty) {
        return const Right(AdminErrorKeys.actionFailed);
      }
      return Left(password);
    } on DioException catch (error) {
      return Right(_mapError(error, AdminErrorKeys.actionFailed));
    } catch (_) {
      return const Right(AdminErrorKeys.actionFailed);
    }
  }

  Future<Either<bool, String>> setAdmin(String userId, bool isAdmin) async {
    try {
      await _dio.put('${userPath(userId)}/admin', data: {'isAdmin': isAdmin});
      return const Left(true);
    } on DioException catch (error) {
      return Right(_mapError(error, AdminErrorKeys.actionFailed));
    } catch (_) {
      return const Right(AdminErrorKeys.actionFailed);
    }
  }

  /// Deletes the account and all of its data.
  Future<Either<bool, String>> deleteUser(String userId) async {
    try {
      await _dio.delete(userPath(userId));
      return const Left(true);
    } on DioException catch (error) {
      return Right(_mapError(error, AdminErrorKeys.actionFailed));
    } catch (_) {
      return const Right(AdminErrorKeys.actionFailed);
    }
  }

  Future<Either<InstanceSettings, String>> getSettings() async {
    try {
      final response = await _dio.get(settingsPath);
      return _settingsFrom(response.data, AdminErrorKeys.loadSettingsFailed);
    } on DioException catch (error) {
      return Right(_mapError(error, AdminErrorKeys.loadSettingsFailed));
    } catch (_) {
      return const Right(AdminErrorKeys.loadSettingsFailed);
    }
  }

  Future<Either<InstanceSettings, String>> updateSettings(
    InstanceSettings settings,
  ) async {
    try {
      final response = await _dio.put(settingsPath, data: settings.toJson());
      return _settingsFrom(response.data, AdminErrorKeys.saveSettingsFailed);
    } on DioException catch (error) {
      return Right(_mapError(error, AdminErrorKeys.saveSettingsFailed));
    } catch (_) {
      return const Right(AdminErrorKeys.saveSettingsFailed);
    }
  }

  Either<InstanceSettings, String> _settingsFrom(
    dynamic data,
    String fallback,
  ) {
    final settings = data is Map
        ? InstanceSettings.fromJson(Map<String, dynamic>.from(data))
        : null;
    return settings == null ? Right(fallback) : Left(settings);
  }

  String _mapError(DioException error, String fallback) {
    final status = error.response?.statusCode;
    if (status == 403) return AdminErrorKeys.forbidden;
    final body = error.response?.data;
    if (status == 400 && body is String && body.trim().isNotEmpty) {
      return body.trim();
    }
    return fallback;
  }
}
