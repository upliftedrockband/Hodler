import 'package:signalr_core/signalr_core.dart';

import '../../environment.dart';

class SignalRService {
  late HubConnection _hubConnection;

  Future<void> startConnection() async {
    _hubConnection = HubConnectionBuilder()
        .withUrl(
            '${Environment.apiUrlHttps}/priceCatalogHub') // Replace with your actual API URL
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
