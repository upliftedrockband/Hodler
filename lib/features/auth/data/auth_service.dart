// import 'package:dio/dio.dart';
// import '../../../environment.dart';
//
// class AuthService {
//   final dio = Dio();
//
//   Future<bool> login(String email, String password) async {
//     try {
//       return true; // todo: remove this line
//       final response = await dio.post(
//         '${Environment.apiUrl}/login',
//         data: {
//           "email": email,
//           "password": password,
//         },
//       );
//
//       print(response);
//       return true;
//     } catch (error) {
//       throw Exception('Failed to fetch items: $error');
//     }
//   }
//
//   Future<bool> register(String email, String password) async {
//     try {
//       final response = await dio.post(
//         '${Environment.apiUrl}/register',
//         data: {
//           "email": email,
//           "password": password,
//         },
//       );
//
//       print(response);
//       return true;
//     } catch (error) {
//       throw Exception('Failed to fetch items: $error');
//     }
//   }
//
// // List<dynamic> _getFailures(Response response) =>
// //     JsonMapper.deserialize<Result<dynamic>>(response.data)!.failures;
// //
// // List<TValue> _getResultsFromResponse<TValue>(Response<dynamic> response) {
// //   final result = JsonMapper.deserialize<Result<dynamic>>(response.data);
// //
// //   if (!result!.isSuccess) {
// //     final failures = _getFailures(response);
// //     log(failures.toString());
// //     return [];
// //   }
// //
// //   final value = JsonMapper.deserialize<List<TValue>>(result.value);
// //   return value ?? [];
// // }
// }
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../../../environment.dart';

class AuthService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Either<String, Map<String, dynamic>>> login(
      String email, String password) async {
    try {
      final response = await _dio.post(
        '${Environment.apiUrl}/login',
        data: {
          "email": email,
          "password": password,
        },
      );

      // Save tokens to secure storage
      final tokenData = response.data as Map<String, dynamic>;
      await _storage.write(key: 'accessToken', value: tokenData['accessToken']);
      await _storage.write(
          key: 'refreshToken', value: tokenData['refreshToken']);

      // Decode the access token to get user information
      final decodedToken = JwtDecoder.decode(tokenData['accessToken']);
      return Right(decodedToken);
    } catch (error) {
      return Left('Login failed: $error');
    }
  }

  Future<Either<String, Map<String, dynamic>>> register(
      String email, String password) async {
    try {
      final response = await _dio.post(
        '${Environment.apiUrl}/register',
        data: {
          "email": email,
          "password": password,
        },
      );

      // Save tokens to secure storage
      final tokenData = response.data as Map<String, dynamic>;
      await _storage.write(key: 'accessToken', value: tokenData['accessToken']);
      await _storage.write(
          key: 'refreshToken', value: tokenData['refreshToken']);

      // Decode the access token to get user information
      final decodedToken = JwtDecoder.decode(tokenData['accessToken']);
      return Right(decodedToken);
    } catch (error) {
      return Left('Registration failed: $error');
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'accessToken');
    await _storage.delete(key: 'refreshToken');
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(key: 'accessToken');
  }
}
