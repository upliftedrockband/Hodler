class TransactionSourceDto {
  final String? identifier;
  final String? name;
  final TransactionSourceType type;

  TransactionSourceDto({
    required this.identifier,
    required this.name,
    required this.type,
  });

  factory TransactionSourceDto.fromJson(Map<String, dynamic> json) {
    final typeValue = json['type'] is int ? json['type'] as int : null;
    var type = TransactionSourceType.values.firstWhere(
      (e) => e.value == typeValue,
      orElse: () => TransactionSourceType.cryptoExchange,
    );
    var identifier = json['identifier'] as String?;
    var name = json['name'] as String?;
    return TransactionSourceDto(identifier: identifier, name: name, type: type);
  }

  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'name': name,
      'type': type.value.toInt(),
    };
  }
}

enum TransactionSourceType {
  wallet(1, 'Wallet'),
  cryptoExchange(2, 'Crypto Exchange');

  final int value;
  final String name;

  const TransactionSourceType(this.value, this.name);
}
