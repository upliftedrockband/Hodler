import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:signalr_core/signalr_core.dart';
import '../domain/portfolio/bitcoin_price_catalog.dart';
import 'price_catalog_event.dart';
import 'price_catalog_state.dart';

class PriceCatalogBloc extends Bloc<PriceCatalogEvent, PriceCatalogState> {
  late HubConnection _hubConnection;

  PriceCatalogBloc() : super(PriceCatalogInitial()) {
    on<ConnectToPriceCatalogHub>(_onConnectToPriceCatalogHub);
    on<BitcoinPriceUpdated>(_onBitcoinPriceUpdated);
  }

  Future<void> _onConnectToPriceCatalogHub(
    ConnectToPriceCatalogHub event,
    Emitter<PriceCatalogState> emit,
  ) async {
    emit(PriceCatalogLoading());

    try {
      _hubConnection = HubConnectionBuilder()
          .withUrl(
              'https://your-api-url/priceCatalogHub') // Replace with your actual API URL
          .build();

      await _hubConnection.start();
      emit(PriceCatalogConnected());

      _hubConnection.on('BitcoinPriceChanged', (arguments) {
        final data = arguments?.first as Map<String, dynamic>;
        final priceCatalog = BitcoinPricePerCurrencyCatalogDto.fromJson(data);
        add(BitcoinPriceUpdated(priceCatalog: priceCatalog));
      });
    } catch (e) {
      emit(PriceCatalogError(message: e.toString()));
    }
  }

  void _onBitcoinPriceUpdated(
    BitcoinPriceUpdated event,
    Emitter<PriceCatalogState> emit,
  ) {
    emit(PriceCatalogUpdated(priceCatalog: event.priceCatalog));
  }

  @override
  Future<void> close() {
    _hubConnection.stop();
    return super.close();
  }
}
