import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';

abstract class NetworkEvent {}

class CheckConnectivity extends NetworkEvent {}

class MarkConnected extends NetworkEvent {}

class MarkDisconnected extends NetworkEvent {}

abstract class NetworkState {}

class NetworkConnected extends NetworkState {}

class NetworkDisconnected extends NetworkState {}

class NetworkBloc extends Bloc<NetworkEvent, NetworkState> {
  Timer? _pingTimer;

  NetworkBloc() : super(NetworkConnected()) {
    on<CheckConnectivity>(_onCheck);
    on<MarkConnected>((_, emit) => emit(NetworkConnected()));
    on<MarkDisconnected>((_, emit) => emit(NetworkDisconnected()));
    _startPing();
  }

  void _startPing() {
    _pingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      add(CheckConnectivity());
    });
  }

  Future<void> _onCheck(
    CheckConnectivity event,
    Emitter<NetworkState> emit,
  ) async {
    final token = await getIt<TokenStorageService>().getAccessToken();
    final isSignedOut = token == null || token.isEmpty;
    if (isSignedOut) {
      return;
    }

    try {
      final dio = getIt<Dio>();
      await dio.get(
        '/api/Portfolio/summary',
        options: Options(
          receiveTimeout: const Duration(seconds: 5),
          sendTimeout: const Duration(seconds: 5),
        ),
      );
      if (state is NetworkDisconnected) {
        emit(NetworkConnected());
      }
    } catch (_) {
      if (state is NetworkConnected) {
        emit(NetworkDisconnected());
      }
    }
  }

  @override
  Future<void> close() {
    _pingTimer?.cancel();
    return super.close();
  }
}
