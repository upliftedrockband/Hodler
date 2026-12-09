import 'package:equatable/equatable.dart';

class AddApiKeyRequestContract extends Equatable {
  final String userId;
  final String apiKeyValue;
  final String apiKeyName;
  final String? secret;
  final String? passphrase;
  const AddApiKeyRequestContract({
    required this.userId,
    required this.apiKeyValue,
    required this.apiKeyName,
    this.secret,
    this.passphrase,
  });
  @override
  List<Object?> get props => [userId, apiKeyValue, apiKeyName, secret, passphrase];
}
