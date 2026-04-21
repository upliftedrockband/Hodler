import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/interceptors/auth_interceptor.dart';
import 'package:hodler/core/services/server_storage_service.dart';
import 'server_event.dart';
import 'server_state.dart';

/// Possible reasons why a server URI fails validation.
enum ServerUriError {
  empty,
  invalidFormat,
}

class ServerBloc extends Bloc<ServerEvent, ServerState> {
  final ServerStorageService _serverStorageService;
  final Dio _dio;
  final AuthInterceptor? _authInterceptor;

  ServerBloc(
    this._serverStorageService,
    this._dio, [
    this._authInterceptor,
  ]) : super(ServerInitial()) {
    on<LoadServerUri>(_onLoadServerUri);
    on<SaveServerUri>(_onSaveServerUri);
    on<ClearServerUri>(_onClearServerUri);
  }

  Future<void> _onLoadServerUri(
    LoadServerUri event,
    Emitter<ServerState> emit,
  ) async {
    emit(ServerLoading());
    final uri = await _serverStorageService.getServerUri();
    if (uri != null) {
      final normalized = _normalizeUri(uri);
      // Persist back if normalization changed the stored value.
      if (normalized != uri) {
        await _serverStorageService.setServerUri(normalized);
      }
      _applyServerUri(normalized);
      emit(ServerConfigured(normalized));
    } else {
      emit(ServerUnconfigured());
    }
  }

  Future<void> _onSaveServerUri(
    SaveServerUri event,
    Emitter<ServerState> emit,
  ) async {
    emit(ServerLoading());
    try {
      final normalized = _normalizeUri(event.uri);
      await _serverStorageService.setServerUri(normalized);
      _applyServerUri(normalized);
      emit(ServerConfigured(normalized));
    } catch (_) {
      emit(ServerError('Failed to save server address.'));
    }
  }

  Future<void> _onClearServerUri(
    ClearServerUri event,
    Emitter<ServerState> emit,
  ) async {
    await _serverStorageService.clearServerUri();
    _applyServerUri('');
    emit(ServerUnconfigured());
  }

  /// Update the Dio instance to point at the new server URI.
  void _applyServerUri(String uri) {
    _dio.options.baseUrl = uri;
    // Also update authDio in the interceptor to keep them in sync
    _authInterceptor?.updateBaseUrl(uri);
  }

  /// Normalize the URI: trim whitespace and remove trailing slash.
  static String _normalizeUri(String raw) {
    var uri = raw.trim();
    if (uri.endsWith('/')) {
      uri = uri.substring(0, uri.length - 1);
    }
    return uri;
  }

  /// Core validation – returns null when [uri] is valid, otherwise a
  /// [ServerUriError] describing the problem.
  ///
  /// Use this in the UI to map the error code to a localized string, and in
  /// [validateUri] to return a plain-English string for unit tests.
  static ServerUriError? checkUri(String? uri) {
    if (uri == null || uri.trim().isEmpty) {
      return ServerUriError.empty;
    }
    final parsed = Uri.tryParse(uri.trim());
    if (parsed == null ||
        !parsed.hasScheme ||
        (parsed.scheme != 'http' && parsed.scheme != 'https') ||
        !parsed.hasAuthority) {
      return ServerUriError.invalidFormat;
    }
    return null;
  }

  /// Convenience wrapper around [checkUri] that returns an English error
  /// string – suitable for unit tests.
  /// Returns null when the URI is valid.
  static String? validateUri(String? uri) {
    return switch (checkUri(uri)) {
      ServerUriError.empty => 'Server address is required.',
      ServerUriError.invalidFormat =>
        'Enter a valid URL starting with http:// or https://.',
      null => null,
    };
  }

  /// Constructs an absolute SignalR hub URL from [serverBaseUri] and a
  /// relative [hubPath] (e.g. `'priceCatalogHub'`).
  ///
  /// The [serverBaseUri] is expected to have no trailing slash (as stored by
  /// [_normalizeUri]), and [hubPath] should be a bare name without a leading
  /// slash. Using `Uri.resolve` avoids accidental double-slash concatenation.
  static String buildHubUrl(String serverBaseUri, String hubPath) {
    return Uri.parse('$serverBaseUri/').resolve(hubPath).toString();
  }
}
