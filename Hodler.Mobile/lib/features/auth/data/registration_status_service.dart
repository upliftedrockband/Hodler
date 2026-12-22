import 'package:dio/dio.dart';
import 'package:hodler/core/utils/dependency_injection.dart';

/// Asks the instance whether it accepts new accounts (`GET /api/Auth/registration`).
///
/// Packaged installs run with sign-up limited to the first account, so after the
/// owner signs up the login screen should stop offering "Create new account".
/// The server enforces the rule on registration either way; this only keeps the
/// screen honest. Any failure (older server without the route, network error)
/// returns null, and the caller keeps the button: an older instance is open.
class RegistrationStatusService {
  RegistrationStatusService(this._dio);

  final Dio _dio;

  static const String statusPath = '/api/Auth/registration';

  Future<bool?> isRegistrationOpen() async {
    try {
      final response = await _dio
          .get(statusPath)
          .timeout(const Duration(seconds: 4));
      final data = response.data;
      if (data is! Map) return null;

      final open = data['open'] ?? data['Open'];
      return open is bool ? open : null;
    } catch (_) {
      return null;
    }
  }
}

/// Resolves the status through the app container. Trees built without
/// dependency injection (widget tests, previews) get null, which keeps sign-up
/// visible exactly like an older server would.
Future<bool?> loadRegistrationOpen() async {
  if (!getIt.isRegistered<RegistrationStatusService>()) return null;
  return getIt<RegistrationStatusService>().isRegistrationOpen();
}
