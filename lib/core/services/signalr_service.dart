import 'package:dio/dio.dart';
import 'package:signalr_core/signalr_core.dart';

import '../utils/dependency_injection.dart';
import '../../features/server_selection/application/server_bloc.dart';

class SignalRService {
  late HubConnection _hubConnection;

  Future<void> startConnection() async {
    // Use Dio's baseUrl, which is always normalized (no trailing slash)
    // by ServerBloc, as the single source of truth for the server address.
    final serverUri = getIt<Dio>().options.baseUrl;
    _hubConnection = HubConnectionBuilder()
        .withUrl(ServerBloc.buildHubUrl(serverUri, 'priceCatalogHub'))
        .build();

    await _hubConnection.start();
  }

  void listenToBitcoinPriceChanges(Function(dynamic) onBitcoinPriceChanged) {
    _hubConnection.on('BitcoinPriceChanged', (arguments) {
      onBitcoinPriceChanged(arguments?.first);
    });
  }

  Future<void> stopConnection() async {
    await _hubConnection.stop();
  }
}
