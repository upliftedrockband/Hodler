import 'package:equatable/equatable.dart';
import '../../auth/domain/user.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final UserModel user;

  const SettingsLoaded({required this.user});

  @override
  List<Object?> get props => [user];
}

class ApiKeyAdded extends SettingsState {}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError({required this.message});

  @override
  List<Object?> get props => [message];
}
