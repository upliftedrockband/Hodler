import 'package:equatable/equatable.dart';

class AddApiKeyRequestContract extends Equatable {
  final String userId;
  final String apiKeyValue;
  final String apiKeyName;
  final String? secret;

  const AddApiKeyRequestContract({
    required this.userId,
    required this.apiKeyValue,
    required this.apiKeyName,
    this.secret,
  });

  @override
  List<Object?> get props => [userId, apiKeyValue, apiKeyName, secret];
}
