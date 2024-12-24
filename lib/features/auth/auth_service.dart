import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:http/browser_client.dart';
import 'package:http/http.dart';

import '../../environment.dart';

class AuthService {
  final client = BrowserClient()..withCredentials = true;

  Future<bool> login(String email, String password) async {

    final response = await client.post(
      Uri.parse('${Environment.apiUrl}/login'),
      body: {
        'email': email,
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      log(response.body);
      // User is authenticated
      return true;
    } else {
      // User is not authenticated
      return false;
    }
  }


  Future<bool> register(String email, String password) async {

    final response = await client.post(
      Uri.parse('${Environment.apiUrl}/register'),
      body: {
        'email': email,
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      log(response.body);
      // User is authenticated
      return true;
    } else {
      // User is not authenticated
      return false;
    }
  }


}

// import 'dart:developer';
//
// import 'package:dart_json_mapper/dart_json_mapper.dart';
// import 'package:dio/dio.dart';
// import 'package:teacher/constants/environment.dart';
// import 'package:teacher/main.dart';
//
// import '../../environment.dart';
//
// class ClassroomsService {
//   late List<ClassroomContract> classrooms;
//
//   Future<List<ClassroomContract>> getClassroomsForTeacher(
//       String teacherId) async {
//     try {
//       final response =
//       await dio.get('${Environment.apiUrl}/classrooms/$teacherId');
//
//       return _getResultsFromResponse<ClassroomContract>(response);
//     } catch (error) {
//       throw Exception('Failed to fetch items: $error');
//     }
//   }
//
//   Future<List<ClassroomContract>> getDummyClassrooms() {
//     return Future(() => ClassroomTestData().classrooms);
//   }
//
//   void addClassroom(ClassroomContract classroom) {
//     classrooms.add(classroom);
//   }
//
//   List<dynamic> _getFailures(Response response) =>
//       JsonMapper.deserialize<Result<dynamic>>(response.data)!.failures;
//
//   List<TValue> _getResultsFromResponse<TValue>(Response<dynamic> response) {
//     final result = JsonMapper.deserialize<Result<dynamic>>(response.data);
//
//     if (!result!.isSuccess) {
//       final failures = _getFailures(response);
//       log(failures.toString());
//       return [];
//     }
//
//     final value = JsonMapper.deserialize<List<TValue>>(result.value);
//     return value ?? [];
//   }
// }
