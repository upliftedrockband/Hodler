import 'package:equatable/equatable.dart';

abstract class ServerEvent extends Equatable {
  const ServerEvent();

  @override
  List<Object?> get props => [];
}

class LoadServerUri extends ServerEvent {
  const LoadServerUri();
}

class SaveServerUri extends ServerEvent {
  final String uri;
  const SaveServerUri(this.uri);

  @override
  List<Object?> get props => [uri];
}

class ClearServerUri extends ServerEvent {
  const ClearServerUri();
}
