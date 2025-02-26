import 'package:cookie_jar/cookie_jar.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import '../../../environment.dart';

// TODO: REMOVE
class AuthService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Either<String, Map<String, dynamic>>> loginAndFetchUserInfo(
    String email,
    String password,
  ) async {
    try {
      final dio = await getDioClient();

      final response = await dio.post(
        '${Environment.apiUrl}/login',
        data: {
          "email": email,
          "password": password,
        },
      );

      if (response.statusCode == 200) {
        final userInfoResponse = await dio.get(
          '${Environment.apiUrl}/manage/info',
        );

        return Right(userInfoResponse.data);
      }

      return Left('Login failed');
    } catch (error) {
      return Left('Login - $error');
    }
  }

  Future<Either<String, Map<String, dynamic>>> register(
      String email, String password) async {
    try {
      final dio = await getDioClient();
      final response = await dio.post(
        '${Environment.apiUrl}/register',
        data: {
          "email": email,
          "password": password,
        },
      );

      return Right(response.data);
    } catch (error) {
      return Left('Registration - $error');
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'accessToken');
    await _storage.delete(key: 'refreshToken');
  }

  Future<Dio> getDioClient() async {
    final dio = Dio();
    final directory = await getApplicationDocumentsDirectory();

    final cookieJar = PersistCookieJar(
        storage: FileStorage(
      '${directory.path}/cookies',
    ));

    dio.interceptors.add(CookieManager(cookieJar));

    return dio;
  }

  Future<Either<String, Map<String, dynamic>>> getUserInfo() async {
    final dio = await getDioClient();
    final userInfoResponse = await dio.get(
      '${Environment.apiUrl}/manage/info',
    );

    if (userInfoResponse.statusCode == 200) {
      return Right(userInfoResponse.data);
    }

    return Left('Not Authenticated');
  }
}
