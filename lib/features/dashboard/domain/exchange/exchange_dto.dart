class ExchangeDto {
  final String id;
  final int cryptoExchangeId;
  final String name;
  final DateTime connectedSince;
  final DateTime? lastSynced;

  ExchangeDto({
    required this.id,
    required this.cryptoExchangeId,
    required this.name,
    required this.connectedSince,
    this.lastSynced,
  });

  factory ExchangeDto.fromJson(Map<String, dynamic> json) => ExchangeDto(
        id: json['id'],
        cryptoExchangeId: json['cryptoExchangeId'] ?? json['exchange'],
        name: json['name'],
        connectedSince: DateTime.parse(json['connectedSince']),
        lastSynced: json['lastSynced'] != null
            ? DateTime.parse(json['lastSynced'])
            : null,
      );
}
