import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/dashboard/data/portfolio_service.dart';
import 'portfolio_event.dart';
import 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final _portfolioService;

  PortfolioBloc({required PortfolioService portfolioService})
      : _portfolioService = portfolioService,
        super(PortfolioInitial()) {
    on<LoadPortfolioSummary>(_onLoadPortfolioSummary);
  }

  Future<void> _onLoadPortfolioSummary(
    LoadPortfolioSummary event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(PortfolioLoading());

    try {
      final summary = await _portfolioService.getPortfolioSummary(event.userId);

      emit(PortfolioSummaryLoaded(portfolioSummary: summary));
    } catch (e) {
      emit(PortfolioError(message: e.toString()));
    }
  }
}
