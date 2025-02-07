import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/portfolio/portfolio_info_dto.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';
import 'portfolio_event.dart';
import 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc() : super(PortfolioInitial()) {
    on<LoadPortfolio>(_onLoadPortfolio);
  }

  Future<void> _onLoadPortfolio(
    LoadPortfolio event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(PortfolioLoading());

    try {
      // Simulate network call or data fetching
      await Future.delayed(const Duration(seconds: 2));

      final portfolioSummary = PortfolioSummaryDto.createTestPortfolioSummary();
      final portfolioInfo = PortfolioInfoDto(
        id: event.portfolioId,
        transactions: [],
      );

      emit(PortfolioLoaded(
        portfolioSummary: portfolioSummary,
        portfolioInfo: portfolioInfo,
      ));
    } catch (e) {
      emit(PortfolioError(message: e.toString()));
    }
  }
}
