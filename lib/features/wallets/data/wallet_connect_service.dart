import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:reown_core/reown_core.dart';
import 'package:reown_sign/reown_sign.dart';

import '../domain/wallet_connect_result.dart';

/// Why a WalletConnect pairing could not produce a public address.
enum WalletConnectFailure {
  notConfigured,
  rejected,
  timeout,
  noAddress,
  unavailable,
}

class WalletConnectException implements Exception {
  const WalletConnectException(this.failure);

  final WalletConnectFailure failure;

  @override
  String toString() => 'WalletConnectException($failure)';
}

/// A pending pairing. [uri] can be rendered as a QR code while [result]
/// completes once the wallet approves the session.
class WalletConnectRequest {
  WalletConnectRequest({
    required this.uri,
    required this.result,
    required Future<void> Function() cancel,
  }) : _cancel = cancel;

  final String uri;
  final Future<WalletConnectResult> result;
  final Future<void> Function() _cancel;

  Future<void> cancel() => _cancel();
}

/// Reads public Bitcoin addresses from a wallet over WalletConnect.
///
/// The app is a tracker, not a signer, so the session is closed as soon as the
/// addresses have been read. No signing requests are ever made.
abstract class WalletConnectClient {
  bool get isConfigured;

  /// Loads server-provided WalletConnect configuration when available. Older
  /// backends and mobile builds fall back to the compile-time defines.
  Future<void> ensureConfiguration();

  Future<WalletConnectRequest> createConnection();

  Future<void> dispose();
}

class WalletConnectService implements WalletConnectClient {
  WalletConnectService({String? projectId, String? relayUrl, Dio? dio})
    : _projectId = _resolveProjectId(projectId),
      _relayUrl = _resolveRelayUrl(relayUrl),
      _dio = dio;

  /// CAIP-2 identifier for Bitcoin mainnet.
  static const bitcoinChainId = 'bip122:000000000019d6689c085ae165831e93';
  static const bitcoinNamespace = 'bip122';
  static const getAccountAddressesMethod = 'getAccountAddresses';
  static const addressesChangedEvent = 'bip122_addressesChanged';
  static const accountAddressesProperty = 'bip122_getAccountAddresses';

  static const approvalTimeout = Duration(minutes: 5);
  static const requestTimeout = Duration(seconds: 20);

  static const _metadata = PairingMetadata(
    name: 'Hodler',
    description:
        'A seamless, secure, no bullshit bitcoin portfolio tracker for everyone.',
    url: AppLinks.githubRepository,
    icons: [
      'https://raw.githubusercontent.com/assemnabill/Hodler/master/web/icons/Icon-512.png',
    ],
  );

  static const maxProjectIdLength = 128;

  static String _resolveProjectId(String? projectId) {
    final value =
        (projectId ?? const String.fromEnvironment('REOWN_PROJECT_ID')).trim();
    return _isValidProjectId(value) ? value : '';
  }

  static bool _isValidProjectId(String value) =>
      value.isNotEmpty &&
      value.length <= maxProjectIdLength &&
      RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(value);

  static String _resolveRelayUrl(String? relayUrl) {
    final value = (relayUrl ?? const String.fromEnvironment('REOWN_RELAY_URL'))
        .trim();
    return _isValidRelayUrl(value) ? value : ReownConstants.DEFAULT_RELAY_URL;
  }

  static bool _isValidRelayUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAuthority) return false;
    if (uri.userInfo.isNotEmpty || uri.fragment.isNotEmpty) return false;

    if (uri.scheme == 'wss') return true;
    if (uri.scheme != 'ws') return false;

    return uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        uri.host == '::1';
  }

  final Dio? _dio;
  String _projectId;
  String _relayUrl;
  String? _configurationBaseUrl;
  bool _configurationLoaded = false;
  Future<ReownSignClient>? _client;

  @override
  bool get isConfigured => _projectId.isNotEmpty;

  @visibleForTesting
  String get projectId => _projectId;

  @visibleForTesting
  String get relayUrl => _relayUrl;

  @override
  Future<void> ensureConfiguration() async {
    final dio = _dio;
    if (dio == null) return;

    final baseUrl = dio.options.baseUrl.trim();
    if (_configurationLoaded && _configurationBaseUrl == baseUrl) return;

    _configurationLoaded = true;
    _configurationBaseUrl = baseUrl;

    try {
      final response = await dio.get('/api/config/walletconnect');
      if (response.statusCode != 200 || response.data is! Map) return;

      final data = Map<String, dynamic>.from(response.data as Map);
      final projectId = (data['projectId'] ?? data['ProjectId'] ?? '')
          .toString()
          .trim();
      final relayUrl = (data['relayUrl'] ?? data['RelayUrl'] ?? '')
          .toString()
          .trim();
      var changed = false;

      if (_isValidProjectId(projectId) && projectId != _projectId) {
        _projectId = projectId;
        changed = true;
      }
      if (_isValidRelayUrl(relayUrl) && relayUrl != _relayUrl) {
        _relayUrl = relayUrl;
        changed = true;
      }

      if (changed) _client = null;
    } catch (_) {
      // Keep the compile-time configuration when the backend predates the
      // runtime configuration endpoint, but allow a retry after a network
      // failure.
      _configurationLoaded = false;
    }
  }

  @override
  Future<WalletConnectRequest> createConnection() async {
    await ensureConfiguration();

    if (!isConfigured) {
      throw const WalletConnectException(WalletConnectFailure.notConfigured);
    }

    final client = await _getClient();
    final ConnectResponse response;
    try {
      response = await client.connect(
        optionalNamespaces: {
          bitcoinNamespace: const RequiredNamespace(
            chains: [bitcoinChainId],
            methods: [getAccountAddressesMethod],
            events: [addressesChangedEvent],
          ),
        },
      );
    } catch (_) {
      throw const WalletConnectException(WalletConnectFailure.unavailable);
    }

    final uri = response.uri;
    if (uri == null) {
      throw const WalletConnectException(WalletConnectFailure.unavailable);
    }

    return WalletConnectRequest(
      uri: uri.toString(),
      result: _completeSession(client, response),
      cancel: () async {
        try {
          await client.core.pairing.disconnect(topic: response.pairingTopic);
        } catch (_) {
          // The pairing may already be gone; nothing left to clean up.
        }
      },
    );
  }

  Future<WalletConnectResult> _completeSession(
    ReownSignClient client,
    ConnectResponse response,
  ) async {
    final SessionData session;
    try {
      session = await response.session.future.timeout(approvalTimeout);
    } on TimeoutException {
      await _closePairing(client, response.pairingTopic);
      throw const WalletConnectException(WalletConnectFailure.timeout);
    } catch (_) {
      await _closePairing(client, response.pairingTopic);
      throw const WalletConnectException(WalletConnectFailure.rejected);
    }

    try {
      final accounts = _accountsFromSession(session);
      final primary = accounts.isNotEmpty ? accounts.first : null;
      // Only the first account is connected; extra accounts in the session
      // must not be merged into one portfolio wallet.
      final addresses = <String>{
        ?primary,
        ..._addressesFromSessionProperties(session),
      };
      if (addresses.isEmpty) {
        throw const WalletConnectException(WalletConnectFailure.noAddress);
      }
      final account = primary ?? addresses.first;

      if (addresses.length == 1) {
        addresses.addAll(await _requestAddresses(client, session, account));
      }

      return WalletConnectResult(
        addresses: List.unmodifiable(addresses),
        walletName: session.peer.metadata.name,
      );
    } finally {
      await _closeSession(client, session);
    }
  }

  Future<ReownSignClient> _getClient() async {
    try {
      return await (_client ??= _createClient());
    } catch (_) {
      _client = null;
      throw const WalletConnectException(WalletConnectFailure.unavailable);
    }
  }

  Future<ReownSignClient> _createClient() {
    return ReownSignClient.createInstance(
      projectId: _projectId,
      relayUrl: _relayUrl,
      metadata: _metadata,
      memoryStore: true,
    );
  }

  static List<String> _accountsFromSession(SessionData session) {
    final accounts = session.namespaces[bitcoinNamespace]?.accounts ?? const [];
    return _dedupe(
      accounts.map((account) {
        final parts = account.split(':');
        return parts.length >= 3 ? parts.sublist(2).join(':') : '';
      }),
    );
  }

  static List<String> _addressesFromSessionProperties(SessionData session) {
    final raw = session.sessionProperties?[accountAddressesProperty];
    if (raw == null || raw.isEmpty) return const [];
    return parseAddresses(raw);
  }

  Future<List<String>> _requestAddresses(
    ReownSignClient client,
    SessionData session,
    String account,
  ) async {
    try {
      final result = await client
          .request(
            topic: session.topic,
            chainId: bitcoinChainId,
            request: SessionRequestParams(
              method: getAccountAddressesMethod,
              params: {'account': account},
            ),
          )
          .timeout(requestTimeout);
      return parseAddresses(result);
    } catch (_) {
      // Wallets are not required to answer this method; the first external
      // address from the approved session is still usable.
      return const [];
    }
  }

  Future<void> _closePairing(ReownSignClient client, String topic) async {
    try {
      await client.core.pairing.disconnect(topic: topic);
    } catch (_) {
      // Already gone.
    }
  }

  Future<void> _closeSession(
    ReownSignClient client,
    SessionData session,
  ) async {
    try {
      await client
          .disconnect(
            topic: session.topic,
            reason: const ReownSignError(
              code: 6000,
              message: 'Hodler only reads public addresses.',
            ),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Best-effort cleanup; the session expiry handles the rest.
    }
  }

  /// Accepts the shapes returned by `getAccountAddresses`: a JSON string, a
  /// list of objects, or an object with an `addresses` key.
  static List<String> parseAddresses(dynamic raw) {
    dynamic value = raw;
    if (value is String) {
      try {
        value = jsonDecode(value);
      } catch (_) {
        return const [];
      }
    }

    if (value is Map) {
      value = value['addresses'] ?? value['address'];
    }

    final result = <String>[];
    if (value is List) {
      for (final item in value) {
        if (item is String) {
          result.add(item);
        } else if (item is Map && item['address'] is String) {
          result.add(item['address'] as String);
        }
      }
    } else if (value is String) {
      result.add(value);
    }

    return _dedupe(result);
  }

  static List<String> _dedupe(Iterable<String> values) {
    final seen = <String>{};
    for (final value in values) {
      final address = value.trim();
      if (address.isNotEmpty) seen.add(address);
    }
    return List.unmodifiable(seen);
  }

  @override
  Future<void> dispose() async {
    final client = _client;
    _client = null;
    if (client == null) return;
    try {
      await (await client).core.relayClient.disconnect();
    } catch (_) {
      // Already disconnected.
    }
  }
}
