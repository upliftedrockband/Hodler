import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/dashboard/data/portfolio_service.dart';
import 'portfolio_event.dart';
import 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final PortfolioService _portfolioService;

  PortfolioBloc(this._portfolioService) : super(PortfolioInitial()) {
    on<LoadPortfolioSummary>(_onLoadPortfolioSummary);
  }

  Future<void> _onLoadPortfolioSummary(
    LoadPortfolioSummary event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(PortfolioLoading());

    final summary = await _portfolioService.getPortfolioSummary();

    summary.fold(
      (summary) => emit(PortfolioSummaryLoaded(portfolioSummary: summary)),
      (error) => emit(PortfolioError(message: error)),
    );
  }
}
