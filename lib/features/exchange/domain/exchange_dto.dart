import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';

class ExchangeDto {
  final String id;
  final CryptoExchangeId cryptoExchangeId;
  final String name;
  final DateTime connectedSince;
  final DateTime? lastSynced;
  final String? maskedApiKey;
  ExchangeDto({
    required this.id,
    required this.cryptoExchangeId,
    required this.name,
    required this.connectedSince,
    this.lastSynced,
    this.maskedApiKey,
  });
  factory ExchangeDto.fromJson(Map<String, dynamic> json) => ExchangeDto(
        id: json['id'],
        cryptoExchangeId: CryptoExchangeId.values.firstWhere(
            (e) => e.index == json['cryptoExchangeId'],
            orElse: () => CryptoExchangeId.unknown),
        name: json['name'],
        connectedSince: DateTime.parse(json['connectedSince']),
        lastSynced: json['lastSynced'] != null
            ? DateTime.parse(json['lastSynced'])
            : null,
        maskedApiKey: json['maskedApiKey'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'cryptoExchangeId': cryptoExchangeId.index,
        'name': name,
        'connectedSince': connectedSince.toIso8601String(),
        'lastSynced': lastSynced?.toIso8601String(),
        'maskedApiKey': maskedApiKey,
      };
}
