import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/server_storage_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/features/dashboard/application/portfolio/price_catalog_event.dart';
import 'package:hodler/features/dashboard/application/portfolio/price_catalog_state.dart';
import 'package:signalr_core/signalr_core.dart';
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
      final serverUri =
          await getIt<ServerStorageService>().getServerUri() ?? '';
      _hubConnection = HubConnectionBuilder()
          .withUrl('$serverUri/priceCatalogHub')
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
