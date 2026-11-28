import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/server_storage_service.dart';
import 'package:hodler/core/utils/embedded_server.dart';

import 'server_event.dart';
import 'server_state.dart';

enum ServerUriError {
  empty,
  invalidFormat,
}

class ServerBloc extends Bloc<ServerEvent, ServerState> {
  final ServerStorageService _serverStorageService;
  final Dio _dio;
  final String? Function() _embeddedServerUri;

  ServerBloc(
    this._serverStorageService,
    this._dio, {
    String? Function()? embeddedServerUri,
  }) : _embeddedServerUri = embeddedServerUri ?? embeddedServerUriOrNull,
       super(ServerInitial()) {
    on<LoadServerUri>(_onLoadServerUri);
    on<SaveServerUri>(_onSaveServerUri);
    on<ClearServerUri>(_onClearServerUri);
  }

  /// Whether the app is served by the Hodler API itself. In that case the
  /// server is already known and must not be selectable.
  bool get isEmbedded => _embeddedServerUri() != null;

  Future<void> _onLoadServerUri(
    LoadServerUri event,
    Emitter<ServerState> emit,
  ) async {
    emit(ServerLoading());
    final embeddedUri = _embeddedServerUri();
    if (embeddedUri != null) {
      _applyServerUri(embeddedUri);
      emit(ServerConfigured(embeddedUri));
      return;
    }

    final uri = await _serverStorageService.getServerUri();
    if (uri != null) {
      final normalized = _normalizeUri(uri);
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
    final embeddedUri = _embeddedServerUri();
    if (embeddedUri != null) {
      _applyServerUri(embeddedUri);
      emit(ServerConfigured(embeddedUri));
      return;
    }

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
    final embeddedUri = _embeddedServerUri();
    if (embeddedUri != null) {
      _applyServerUri(embeddedUri);
      emit(ServerConfigured(embeddedUri));
      return;
    }

    await _serverStorageService.clearServerUri();
    _applyServerUri('');
    emit(ServerUnconfigured());
  }

  void _applyServerUri(String uri) {
    _dio.options.baseUrl = uri;
  }

  static String _normalizeUri(String raw) {
    var uri = raw.trim();
    if (uri.endsWith('/')) {
      uri = uri.substring(0, uri.length - 1);
    }
    return uri;
  }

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

  static String? validateUri(String? uri) {
    return switch (checkUri(uri)) {
      ServerUriError.empty => 'Server address is required.',
      ServerUriError.invalidFormat =>
        'Enter a valid URL starting with http:// or https://.',
      null => null,
    };
  }

  static String buildHubUrl(String serverBaseUri, String hubPath) {
    return Uri.parse('$serverBaseUri/').resolve(hubPath).toString();
  }
}
