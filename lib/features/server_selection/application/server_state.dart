import 'package:equatable/equatable.dart';

abstract class ServerState extends Equatable {
  const ServerState();

  @override
  List<Object?> get props => [];
}

class ServerInitial extends ServerState {
  final String uri = "http://localhost:5469";
}

class ServerLoading extends ServerState {}

class ServerConfigured extends ServerState {
  final String uri;

  const ServerConfigured(this.uri);

  @override
  List<Object?> get props => [uri];
}

class ServerUnconfigured extends ServerState {}

class ServerError extends ServerState {
  final String message;

  const ServerError(this.message);

  @override
  List<Object?> get props => [message];
}
