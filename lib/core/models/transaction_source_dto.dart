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
    return TransactionSourceDto(
      identifier: json['identifier'] as String,
      name: json['name'] as String,
      type: json['type'] as TransactionSourceType,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'name': name,
      'type': type.index.toInt(),
    };
  }
}

enum TransactionSourceType {
  wallet(0, 'Wallet'),
  cryptoExchange(1, 'Crypto Exchange');

  final int value;
  final String name;

  const TransactionSourceType(this.value, this.name);
}
