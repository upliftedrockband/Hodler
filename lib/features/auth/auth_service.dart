import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:http/browser_client.dart';

import '../../environment.dart';

class AuthService {
  final dio = Dio();

  Future<bool> login(String email, String password) async {
    try {
      final response = await dio.post(
        '${Environment.apiUrl}/login',
        data: {
          "email": email,
          "password": password,
        },
      );

      print(response);
      return true;
    } catch (error) {
      throw Exception('Failed to fetch items: $error');
    }
  }

  Future<bool> register(String email, String password) async {
    try {
      final response = await dio.post(
        '${Environment.apiUrl}/register',
        data: {
          "email": email,
          "password": password,
        },
      );

      print(response);
      return true;
    } catch (error) {
      throw Exception('Failed to fetch items: $error');
    }
  }

// List<dynamic> _getFailures(Response response) =>
//     JsonMapper.deserialize<Result<dynamic>>(response.data)!.failures;
//
// List<TValue> _getResultsFromResponse<TValue>(Response<dynamic> response) {
//   final result = JsonMapper.deserialize<Result<dynamic>>(response.data);
//
//   if (!result!.isSuccess) {
//     final failures = _getFailures(response);
//     log(failures.toString());
//     return [];
//   }
//
//   final value = JsonMapper.deserialize<List<TValue>>(result.value);
//   return value ?? [];
// }
}
