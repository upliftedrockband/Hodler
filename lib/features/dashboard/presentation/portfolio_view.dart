import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../application/portfolio_bloc.dart';
import '../application/portfolio_event.dart';
import '../application/portfolio_state.dart';

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        var portfolioId = '123';
        return PortfolioBloc()..add(LoadPortfolio(portfolioId: portfolioId));
      },
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          if (state is PortfolioLoading) {
            return LoadingIndicator();
          } else if (state is PortfolioLoaded) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                      'Portfolio Value: ${state.portfolioSummary.portfolioValue.amount}'),
                  Text('Total Bitcoin: ${state.portfolioSummary.totalBitcoin}'),
                ],
              ),
            );
          } else if (state is PortfolioError) {
            return Center(child: Text('Error: ${state.message}'));
          } else {
            return Center(child: Text('Initial State'));
          }
        },
      ),
    );
  }
}
