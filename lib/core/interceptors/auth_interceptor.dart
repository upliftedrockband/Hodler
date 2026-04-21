import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/token_parser.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

/// Interceptor that handles JWT token refresh and authentication errors.
class AuthInterceptor extends Interceptor {
  final TokenStorageService tokenStorage;
  final Dio dio;
  final Dio authDio; // Separate Dio instance for auth calls to avoid recursion
  AuthBloc? authBloc;

  // Instance-level set to prevent race conditions across multiple interceptor instances
  final Set<String> _retryingRequests = {};
  
  // Synchronization for refresh operations using Completer to prevent concurrent refresh calls
  Completer<bool>? _refreshCompleter;

  AuthInterceptor({
    required this.tokenStorage,
    required this.dio,
    required this.authDio,
  });

  /// Call this after AuthBloc is created to enable automatic logout on auth failures.
  void setAuthBloc(AuthBloc bloc) {
    authBloc = bloc;
  }

  /// Update the base URL for both dio instances.
  /// Called by ServerBloc when the server address changes.
  void updateBaseUrl(String newBaseUrl) {
    authDio.options.baseUrl = newBaseUrl;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip token refresh for auth endpoints to avoid infinite loops
    // Use startsWith for precise matching of auth-related endpoints
    if (options.path.startsWith('/api/Auth/')) {
      final token = await tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    }

    // Check if token needs refresh before making the request
    final shouldRefresh = await _shouldRefreshToken();
    if (shouldRefresh) {
      debugPrint('Token is expired or expiring soon, refreshing...');
      
      // Use shared refresh future to prevent concurrent refresh calls
      final refreshed = await _getOrStartRefresh();
      
      if (!refreshed) {
        debugPrint('Token refresh failed, triggering logout');
        authBloc?.add(LogoutEvent());
        return handler.reject(
          DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 401,
              statusMessage: 'Token expired and refresh failed',
            ),
          ),
        );
      }
    }

    // Add access token to request
    final token = await tokenStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    return handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    // Skip retry logic for auth endpoints to prevent infinite loops
    // Use startsWith for precise matching of auth-related endpoints
    if (err.requestOptions.path.startsWith('/api/Auth/')) {
      return handler.next(err);
    }

    // Create a unique key for this request to prevent duplicate retries
    // Use the method, path, and request-specific hash code to identify this request instance
    final requestKey =
        '${err.requestOptions.method}:${err.requestOptions.path}:${err.requestOptions.hashCode}';

    // If already retrying this request, don't retry again
    if (_retryingRequests.contains(requestKey)) {
      _retryingRequests.remove(requestKey);
      return handler.next(err);
    }

    // Handle 401 Unauthorized errors
    if (err.response?.statusCode == 401) {
      debugPrint('Received 401 error, attempting token refresh...');

      // Use shared refresh future to prevent concurrent refresh calls
      final refreshed = await _getOrStartRefresh();

      if (refreshed) {
        // Mark this request as being retried to prevent loops
        _retryingRequests.add(requestKey);

        // Retry the original request with the new token using authDio to bypass interceptor
        try {
          final token = await tokenStorage.getAccessToken();
          final options = err.requestOptions;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Use authDio to bypass the interceptor and prevent infinite recursion
          final response = await authDio.fetch(options);
          _retryingRequests.remove(requestKey);
          return handler.resolve(response);
        } catch (e) {
          _retryingRequests.remove(requestKey);
          debugPrint('Retry after token refresh failed: $e');
          // Refresh worked but retry failed, trigger logout
          authBloc?.add(LogoutEvent());
          return handler.next(err);
        }
      } else {
        // Token refresh failed, trigger logout
        debugPrint('Token refresh failed on 401, logging out user');
        authBloc?.add(LogoutEvent());
      }
    }

    return handler.next(err);
  }

  /// Gets the in-progress refresh future or starts a new one if none exists.
  /// This ensures only one refresh operation happens at a time using a Completer.
  Future<bool> _getOrStartRefresh() async {
    // If refresh is already in progress, wait for it
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      debugPrint('Refresh already in progress, waiting...');
      return await _refreshCompleter!.future;
    }

    // Create a new completer and start refresh operation
    _refreshCompleter = Completer<bool>();
    
    try {
      final result = await _refreshToken();
      _refreshCompleter!.complete(result);
      return result;
    } catch (e) {
      debugPrint('Refresh operation failed with exception: $e');
      _refreshCompleter!.complete(false);
      return false;
    }
  }

  /// Checks if the access token is expired or will expire soon (within 1 minute).
  Future<bool> _shouldRefreshToken() async {
    final token = await tokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      return false;
    }

    try {
      // Check if token is expired or will expire in the next 60 seconds
      final isExpired = JwtDecoder.isExpired(token);
      if (isExpired) {
        return true;
      }

      // Get expiration date and check if within 60 seconds
      final expirationDate = JwtDecoder.getExpirationDate(token);
      final now = DateTime.now();
      final difference = expirationDate.difference(now);

      // Refresh if token expires within 60 seconds
      return difference.inSeconds < 60;
    } catch (e) {
      debugPrint('Error checking token expiration: $e');
      return false;
    }
  }

  /// Attempts to refresh the access token using the refresh token.
  /// Returns true if successful, false otherwise.
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await tokenStorage.getRefreshToken();
      final accessToken = await tokenStorage.getAccessToken();

      if (refreshToken == null ||
          refreshToken.isEmpty ||
          accessToken == null ||
          accessToken.isEmpty) {
        debugPrint('No refresh token available');
        return false;
      }

      // Use the separate authDio instance to avoid triggering this interceptor
      final response = await authDio.post(
        '/api/Auth/refresh',
        data: {
          "refreshToken": refreshToken,
          "accessToken": accessToken,
        },
      );

      if (response.statusCode == 200) {
        await _saveTokensFromResponse(response.data);
        debugPrint('Token refreshed successfully');
        return true;
      }

      debugPrint('Token refresh failed with status: ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('Token refresh error: $e');
      return false;
    }
  }

  /// Parses and saves tokens from the API response.
  Future<void> _saveTokensFromResponse(dynamic data) async {
    final tokens = TokenParser.parseTokensFromResponse(data);
    final accessToken = tokens['accessToken'];
    final refreshToken = tokens['refreshToken'];

    if (accessToken != null && accessToken.isNotEmpty) {
      await tokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }
  }
}
