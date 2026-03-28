import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/server_storage_service.dart';
import 'server_event.dart';
import 'server_state.dart';

class ServerBloc extends Bloc<ServerEvent, ServerState> {
  final ServerStorageService _serverStorageService;
  final Dio _dio;

  ServerBloc(this._serverStorageService, this._dio) : super(ServerInitial()) {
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
      _applyServerUri(uri);
      emit(ServerConfigured(uri));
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
  }

  /// Normalize the URI: trim whitespace and remove trailing slash.
  static String _normalizeUri(String raw) {
    var uri = raw.trim();
    if (uri.endsWith('/')) {
      uri = uri.substring(0, uri.length - 1);
    }
    return uri;
  }

  /// Validate that [uri] has an http or https scheme and a host.
  /// Returns null if valid, otherwise an English error string.
  static String? validateUri(String? uri) {
    if (uri == null || uri.trim().isEmpty) {
      return 'Server address is required.';
    }
    final parsed = Uri.tryParse(uri.trim());
    if (parsed == null ||
        !parsed.hasScheme ||
        !parsed.scheme.startsWith('http') ||
        !parsed.hasAuthority) {
      return 'Enter a valid URL starting with http:// or https://';
    }
    return null;
  }
}
