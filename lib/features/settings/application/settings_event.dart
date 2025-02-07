import 'package:equatable/equatable.dart';

import '../domain/add_api_key_request.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {
  final String userId;

  const LoadSettings({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class AddApiKey extends SettingsEvent {
  final AddApiKeyRequestContract request;

  const AddApiKey({required this.request});

  @override
  List<Object?> get props => [request];
}
