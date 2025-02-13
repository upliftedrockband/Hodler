import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/auth/application/auth_bloc.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../auth/application/auth_state.dart';
import '../application/portfolio_bloc.dart';
import '../application/portfolio_event.dart';
import '../application/portfolio_state.dart';

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        var userId = (getIt<AuthBloc>().state as AuthAuthenticated).userId;
        return getIt<PortfolioBloc>()
          ..add(LoadPortfolioSummary(userId: userId));
      },
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: _buildPortfolioBloc,
      ),
    );
  }

  Widget _buildPortfolioBloc(context, state) {
    if (state is PortfolioLoading) {
      return LoadingIndicator();
    } else if (state is PortfolioSummaryLoaded) {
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
  }
}
