import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_overview.dart';
import 'package:identity_demo/features/dashboard/presentation/portfolio_value.dart';

import '../../../core/widgets/page_wrapper.dart';
import '../../../core/widgets/section_header.dart';
import '../../auth/application/auth_bloc.dart';
import '../../auth/application/auth_event.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  String? selectedTimeInterval;

  @override
  Widget build(BuildContext context) {
    const separator = SizedBox(height: 24);
    return PageWrapper(
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: Theme.of(context).colorScheme.surfaceTint,
          body: SingleChildScrollView(
            primary: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => context.read<AuthBloc>().add(LogoutEvent()),
                  icon: Icon(Icons.logout),
                ),
                PortfolioValue(),
                separator,
                PortfolioOverview(),
                // TODO: Uncomment and implement Connected Exchanges section
                // _buildCryptoExchangesSection(context),
                // separator,
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Crypto Exchange Section
  Widget _buildCryptoExchangesSection(BuildContext context) {
    final exchanges = [
      {
        'name': 'Binance',
        'connectedSince': 'Dec 2023',
      },
      {
        'name': 'Coinbase Pro',
        'connectedSince': 'Nov 2023',
      },
      {
        'name': 'Kraken',
        'connectedSince': 'Jan 2024',
      },
      {
        'name': 'Kraken',
        'connectedSince': 'Jan 2024',
      },
      {
        'name': 'Kraken',
        'connectedSince': 'Jan 2024',
      },
      {
        'name': 'Kraken',
        'connectedSince': 'Jan 2024',
      },
      {
        'name': 'Kraken',
        'connectedSince': 'Jan 2024',
      },
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceTint,
        boxShadow: [
          BoxShadow(
            blurRadius: 4,
            color: Colors.black.withOpacity(0.1),
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SectionHeader(
                  title: 'Connected Exchanges',
                  icon: Icons.currency_exchange,
                ),
                IconButton(
                  onPressed: () {
                    print('Add Exchange Pressed');
                  },
                  icon: Icon(Icons.add_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final exchange = exchanges[index];

                return Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.tertiary,
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exchange['name']!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.0,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Connected since ${exchange['connectedSince']}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSecondary,
                                      letterSpacing: 0.0,
                                    ),
                              ),
                              const SizedBox(height: 4),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
