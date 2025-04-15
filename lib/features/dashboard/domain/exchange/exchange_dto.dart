class ExchangeDto {
  final String id;
  final String name;
  final DateTime connectedSince;

  ExchangeDto({
    required this.id,
    required this.name,
    required this.connectedSince,
  });

  factory ExchangeDto.fromJson(Map<String, dynamic> json) => ExchangeDto(
        id: json['id'],
        name: json['name'],
        connectedSince: DateTime.parse(json['connectedSince']),
      );
}
// todo: implement endpoint RetrieveConnectedExchanges => List<ExchangeDto> and add to contract
