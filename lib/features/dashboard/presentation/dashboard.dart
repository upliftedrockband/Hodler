import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/widgets/loading_indicator.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_event.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_state.dart';
import 'package:identity_demo/features/dashboard/presentation/exchange/exchange_item.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_overview.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../application/portfolio/portfolio_bloc.dart';
import '../application/portfolio/portfolio_event.dart';
import '../application/portfolio/portfolio_state.dart';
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
        }
        if (state is PortfolioSummaryLoading ||
            state is PortfolioChartLoading) {
          notificationService.showSnackBar(context, 'Loading...');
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
      _portfolioChartData != null
          ? PortfolioValue(chartData: _portfolioChartData!)
          : const PortfolioValuePlaceholder(),
      _portfolioSummary != null
          ? PortfolioOverview(summaryData: _portfolioSummary!)
          : const PortfolioOverviewPlaceholder(),
      // TODO: Uncomment and implement Connected Exchanges section
      // _buildCryptoExchangesSection(context),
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
                ..add(LoadPortfolioChart())
                ..add(LoadPortfolioSummary());
            },
            child: SingleChildScrollView(
              primary: false,
              child: Column(mainAxisSize: MainAxisSize.min, children: sections),
            ),
          ),
        ),
      ),
    );
  }

  // Crypto Exchange Section
  Widget _buildCryptoExchangesSection(BuildContext context) {
    return BlocBuilder<ExchangeBloc, ExchangeState>(
      builder: (context, state) {
        if (state is ExchangeLoading) {
          return Center(child: CircularProgressIndicator());
        } else if (state is ExchangeError) {
          return Center(child: Text('Error: ${state.message}'));
        } else if (state is ExchangesLoaded) {
          return Column(
            children: [
              ListTile(
                title: Text('+ Connect Exchange',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary)),
                leading: Icon(Icons.qr_code_scanner,
                    color: Theme.of(context).colorScheme.primary),
                onTap: () => _showConnectExchangeModal(context),
              ),
              ListView.separated(
                separatorBuilder: (_, __) => const SizedBox(height: 5),
                itemCount: state.exchanges.length,
                itemBuilder: (ctx, i) => Dismissible(
                  key: Key(state.exchanges[i].name),
                  background: Container(color: Colors.red),
                  onDismissed: (d) => context
                      .read<ExchangeBloc>()
                      .add(RemoveExchange(state.exchanges[i].id)),
                  child: ExchangeItem(
                    exchange: state.exchanges[i],
                    onDelete: () {},
                  ),
                ),
              ),
            ],
          );
        }

        return SizedBox.shrink();
      },
    );
  }

  void _showConnectExchangeModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: context.read<ExchangeBloc>(),
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Text('Scan Exchange QR Code',
                  style: Theme.of(context).textTheme.headlineSmall),
              // todo
              // IconButton(
              //   icon: Icon(Icons.qr_code_scanner),
              //   onPressed: () => context.read<ExchangeBloc>().add(
              //       ScanExchangeQR(qrData: 'data', exchangeName: 'exname')),
              // ),
              // Exchange list implementation
            ],
          ),
        ),
      ),
    );
  }

// Widget _buildCryptoExchangesSection(BuildContext context) {
//   final exchange = [
//     {
//       'name': 'Binance',
//       'connectedSince': 'Dec 2023',
//     },
//     {
//       'name': 'Coinbase Pro',
//       'connectedSince': 'Nov 2023',
//     },
//     {
//       'name': 'Kraken',
//       'connectedSince': 'Jan 2024',
//     },
//     {
//       'name': 'Kraken',
//       'connectedSince': 'Jan 2024',
//     },
//     {
//       'name': 'Kraken',
//       'connectedSince': 'Jan 2024',
//     },
//     {
//       'name': 'Kraken',
//       'connectedSince': 'Jan 2024',
//     },
//     {
//       'name': 'Kraken',
//       'connectedSince': 'Jan 2024',
//     },
//   ];
//
//   return Container(
//     width: double.infinity,
//     decoration: BoxDecoration(
//       color: Theme.of(context).colorScheme.surfaceTint,
//       boxShadow: [
//         BoxShadow(
//           blurRadius: 4,
//           color: Colors.black.withOpacity(0.1),
//           offset: const Offset(0, 2),
//           spreadRadius: 0,
//         ),
//       ],
//       borderRadius: BorderRadius.circular(12),
//     ),
//     child: Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const SectionHeader(
//                 title: 'Connected Exchanges',
//                 icon: Icons.currency_exchange,
//               ),
//               IconButton(
//                 onPressed: () {
//                   print('Add Exchange Pressed');
//                 },
//                 icon: Icon(Icons.add_rounded),
//                 style: IconButton.styleFrom(
//                   backgroundColor: Theme.of(context).colorScheme.secondary,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           ListView.separated(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: 3,
//             separatorBuilder: (context, index) => const SizedBox(height: 12),
//             itemBuilder: (context, index) {
//               final exchange = exchange[index];
//
//               return Container(
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).colorScheme.surfaceTint,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: Theme.of(context).colorScheme.tertiary,
//                     width: 1,
//                   ),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(12),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               exchange['name']!,
//                               style: Theme.of(context)
//                                   .textTheme
//                                   .bodyLarge
//                                   ?.copyWith(
//                                     fontFamily: 'Inter',
//                                     fontWeight: FontWeight.w600,
//                                     letterSpacing: 0.0,
//                                   ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               'Connected since ${exchange['connectedSince']}',
//                               style: Theme.of(context)
//                                   .textTheme
//                                   .bodyMedium
//                                   ?.copyWith(
//                                     color: Theme.of(context)
//                                         .colorScheme
//                                         .onSecondary,
//                                     letterSpacing: 0.0,
//                                   ),
//                             ),
//                             const SizedBox(height: 4),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     ),
//   );
// }
//
//
}

class PortfolioValuePlaceholder extends StatelessWidget {
  const PortfolioValuePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoadingIndicator();
  }
}

class PortfolioOverviewPlaceholder extends StatelessWidget {
  const PortfolioOverviewPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoadingIndicator();
  }
}
