import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/features/dashboard/application/portfolio/price_catalog_event.dart';
import 'package:hodler/features/dashboard/application/portfolio/price_catalog_state.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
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
      // Use Dio's baseUrl, which is always normalized (no trailing slash)
      // by ServerBloc, as the single source of truth for the server address.
      final serverUri = getIt<Dio>().options.baseUrl;
      _hubConnection = HubConnectionBuilder()
          .withUrl(ServerBloc.buildHubUrl(serverUri, 'priceCatalogHub'))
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
