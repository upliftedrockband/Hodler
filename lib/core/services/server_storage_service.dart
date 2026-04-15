import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class ServerStorageService {
  Future<String?> getServerUri();
  Future<void> setServerUri(String uri);
  Future<void> clearServerUri();
}

class ServerStorageServiceImpl implements ServerStorageService {
  static const String _serverUriKey = 'server_uri';
  final FlutterSecureStorage _secureStorage;

  ServerStorageServiceImpl()
      : _secureStorage = const FlutterSecureStorage();

  @override
  Future<String?> getServerUri() async {
    try {
      final uri = await _secureStorage.read(key: _serverUriKey);
      if (uri != null && uri.isNotEmpty) {
        return uri;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> setServerUri(String uri) async {
    await _secureStorage.write(key: _serverUriKey, value: uri);
  }

  @override
  Future<void> clearServerUri() async {
    await _secureStorage.delete(key: _serverUriKey);
  }
}
