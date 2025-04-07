import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/price_catalog_event.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/price_catalog_state.dart';
import 'package:signalr_core/signalr_core.dart';
import '../../../../environment.dart';
import '../../domain/portfolio/bitcoin_price_catalog.dart';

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
          .withUrl('${Environment.apiUrl}/priceCatalogHub')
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
