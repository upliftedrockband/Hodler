import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hodler/core/services/server_storage_service.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/account_key.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';

import '../domain/portfolio/bitcoin_wallet_dto.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';
import '../domain/portfolio/portfolio_value_chart_dto.dart';

/// Persists the last successfully loaded dashboard snapshot so a returning
/// user sees real numbers immediately instead of the loading skeleton, even
/// before (or without) the API answering.
///
/// The snapshot is scoped to the signed-in account *and* the configured
/// server: switching either one never leaks another portfolio's numbers, and
/// no cache is read when there is no session.
abstract class PortfolioCacheService {
  Future<PortfolioSummaryDto?> getSummary();
  Future<PortfolioValueChartDto?> getChart();
  Future<List<BitcoinWalletDto>?> getWallets();
  Future<List<ExchangeDto>?> getExchanges();

  Future<void> saveSummary(PortfolioSummaryDto summary);
  Future<void> saveChart(PortfolioValueChartDto chart);
  Future<void> saveWallets(List<BitcoinWalletDto> wallets);
  Future<void> saveExchanges(List<ExchangeDto> exchanges);
}

class PortfolioCacheServiceImpl implements PortfolioCacheService {
  static const String _prefix = 'portfolio_cache';

  final FlutterSecureStorage _secureStorage;
  final TokenStorageService _tokenStorage;
  final ServerStorageService _serverStorage;

  PortfolioCacheServiceImpl({
    required TokenStorageService tokenStorage,
    required ServerStorageService serverStorage,
    FlutterSecureStorage secureStorage = const FlutterSecureStorage(),
  }) : _tokenStorage = tokenStorage,
       _serverStorage = serverStorage,
       _secureStorage = secureStorage;

  Future<String?> _key(String entry) async {
    try {
      final token = await _tokenStorage.getAccessToken();
      final accountKey = accountKeyFromAccessToken(token);
      final serverUri = await _serverStorage.getServerUri();
      if (accountKey == null || accountKey.isEmpty || serverUri == null) {
        return null;
      }
      final scope = base64Url.encode(utf8.encode('$accountKey|$serverUri'));
      return '$_prefix.$scope.$entry';
    } catch (_) {
      return null;
    }
  }

  @override
  Future<PortfolioSummaryDto?> getSummary() async {
    final json = await _readJson('summary');
    if (json == null) return null;
    try {
      return PortfolioSummaryDto.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<PortfolioValueChartDto?> getChart() async {
    final json = await _readJson('chart');
    if (json == null) return null;
    try {
      return PortfolioValueChartDto.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<BitcoinWalletDto>?> getWallets() async {
    final raw = await _read('wallets');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .map(
            (item) => BitcoinWalletDto.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<ExchangeDto>?> getExchanges() async {
    final raw = await _read('exchanges');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .map((item) => ExchangeDto.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSummary(PortfolioSummaryDto summary) {
    return _write('summary', jsonEncode(summary.toJson()));
  }

  @override
  Future<void> saveChart(PortfolioValueChartDto chart) {
    return _write('chart', jsonEncode(chart.toJson()));
  }

  @override
  Future<void> saveWallets(List<BitcoinWalletDto> wallets) {
    return _write(
      'wallets',
      jsonEncode(wallets.map((wallet) => wallet.toJson()).toList()),
    );
  }

  @override
  Future<void> saveExchanges(List<ExchangeDto> exchanges) {
    return _write(
      'exchanges',
      jsonEncode(exchanges.map((exchange) => exchange.toJson()).toList()),
    );
  }

  Future<Map<String, dynamic>?> _readJson(String entry) async {
    final raw = await _read(entry);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _read(String entry) async {
    try {
      final key = await _key(entry);
      if (key == null) return null;
      final value = await _secureStorage.read(key: key);
      if (value == null || value.isEmpty) return null;
      return value;
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String entry, String value) async {
    try {
      final key = await _key(entry);
      if (key == null) return;
      await _secureStorage.write(key: key, value: value);
    } catch (_) {
      // A cache write failure must never break the dashboard update itself.
    }
  }
}
