import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/widgets/loading_indicator.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_overview.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/connected_wallets.dart';
import 'package:identity_demo/features/dashboard/presentation/exchange/connected_exchanges.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../application/portfolio/portfolio_bloc.dart';
import '../application/portfolio/portfolio_event.dart';
import '../application/portfolio/portfolio_state.dart';
import '../application/exchange/exchange_bloc.dart';
import '../application/exchange/exchange_event.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  PortfolioSummaryDto? _portfolioSummary;
  PortfolioChartLoaded? _portfolioChartData;

  final notificationService = getIt<NotificationService>();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  String? selectedTimeInterval;

  @override
  void initState() {
    super.initState();
    context.read<PortfolioBloc>()
      ..add(const LoadPortfolioChart())
      ..add(const LoadPortfolioSummary())
      ..add(const LoadConnectedWallets());

    context.read<ExchangeBloc>().add(const LoadExchanges());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: (BuildContext context, PortfolioState state) {
        if (state is PortfolioChartLoaded) {
          setState(() {
            _portfolioChartData = state;
          });
        }
        if (state is PortfolioSummaryLoaded) {
          setState(() => _portfolioSummary = state.portfolioSummary);
        } else if (state is PortfolioError) {
          notificationService.error(context, state.message);
        } else {
          notificationService.hideCurrentSnackBar(context);
          setState(() {});
        }
      },
      child: buildDashboardPage(context, context.read<PortfolioBloc>().state),
    );
  }

  PageWrapper buildDashboardPage(
    BuildContext context,
    PortfolioState state,
  ) {
    final sections = [
      // todo refactor analog to connected wallets
      _portfolioChartData != null
          ? PortfolioValue(chartData: _portfolioChartData!)
          : const PortfolioValuePlaceholder(),
      // todo refactor analog to connected wallets
      PortfolioOverview(summaryData: _portfolioSummary),
      const ConnectedWallets(),
      const ConnectedExchanges(),
    ];

    return PageWrapper(
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: Theme.of(context).colorScheme.surfaceTint,
          body: RefreshIndicator(
            onRefresh: () async {
              context.read<PortfolioBloc>()
                ..add(const LoadPortfolioChart())
                ..add(const LoadPortfolioSummary())
                ..add(const LoadConnectedWallets());
              context.read<ExchangeBloc>().add(const LoadExchanges());
            },
            child: SingleChildScrollView(
              primary: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: sections,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PortfolioValuePlaceholder extends StatelessWidget {
  const PortfolioValuePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoadingIndicator();
  }
}
