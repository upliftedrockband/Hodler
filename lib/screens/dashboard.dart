import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart'; // For the chart

class AltDashboardWidget extends StatefulWidget {
  const AltDashboardWidget({super.key});

  @override
  State<AltDashboardWidget> createState() => _AltDashboardWidgetState();
}

class _AltDashboardWidgetState extends State<AltDashboardWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  String? selectedTimeInterval;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Theme.of(context).colorScheme.surfaceTint,
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            primary: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Portfolio Value Section
                _buildPortfolioValueSection(context),
                const SizedBox(height: 24),

                // Portfolio Overview Section
                _buildPortfolioOverviewSection(context),
                const SizedBox(height: 24),

                // Connected Wallets Section
                _buildConnectedWalletsSection(context),
                const SizedBox(height: 24),

                // Crypto Exchanges Section
                _buildCryptoExchangesSection(context),
                const SizedBox(height: 24),

                // Action Buttons Section
                _buildActionButtonsSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Portfolio Value Section
  Widget _buildPortfolioValueSection(BuildContext context) {
    const timeIntervals = ['1D', '1M', '6M', '1Y', '3Y', 'Max'];
    var portfolioValue = '\$247,892.45';
    var portfolioProfitLossPercent = '+15.4%';
    const lastUpdatedInfo = 'Last updated: Today, 2:30 PM';

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0x321D2428),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Align(
                        alignment: AlignmentDirectional(-1, 0),
                        child: Text(
                          'Portfolio Value',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            color: Colors.grey,
                            letterSpacing: 0.0,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            portfolioValue,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontFamily: 'Inter Tight',
                              letterSpacing: 0.0,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0x1A22C55E),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    const Icon(
                                      Icons.trending_up_rounded,
                                      color: Color(0xFF22C55E),
                                      size: 16,
                                    ),
                                    Text(
                                      portfolioProfitLossPercent,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        fontFamily: 'Inter',
                                        color: const Color(0xFF22C55E),
                                        letterSpacing: 0.0,
                                      ),
                                    ),
                                  ].divide(const SizedBox(width: 4)),
                                ),
                              ),
                            ),
                          ),
                        ].divide(const SizedBox(width: 8)),
                      ),
                      const Align(
                        alignment: AlignmentDirectional(-1, 0),
                        child: Text(
                          lastUpdatedInfo,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            letterSpacing: 0.0,
                          ),
                        ),
                      ),
                    ].divide(const SizedBox(height: 8)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: 370,
                height: 230,
                // child: LineChart(
                //   LineChartData(
                //     lineBarsData: [
                //       LineChartBarData(
                //         spots: [
                //           FlSpot(0, 1),
                //           FlSpot(1, 3),
                //           FlSpot(2, 2),
                //           FlSpot(3, 5),
                //           FlSpot(4, 4),
                //         ],
                //         isCurved: true,
                //         color: Theme.of(context).colorScheme.secondary,
                //         barWidth: 2,
                //         belowBarData: BarAreaData(
                //           show: true,
                //           color: Theme.of(context).colorScheme.secondary.withOpacity(0.3),
                //         ),
                //         dotData: FlDotData(show: false),
                //       ),
                //     ],
                //     borderData: FlBorderData(show: false),
                //     titlesData: FlTitlesData(show: false),
                //     gridData: FlGridData(show: false),
                //   ),
                // ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: timeIntervals.map((interval) {
                  return ChoiceChip(
                    showCheckmark: false,
                    label: Text(interval),
                    selected: selectedTimeInterval == interval,
                    onSelected: (selected) {
                      setState(() {
                        selectedTimeInterval = selected ? interval : null;
                      });
                    },
                    selectedColor: Theme.of(context).colorScheme.secondary,
                    labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFamily: 'Inter',
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontSize: 12,
                      letterSpacing: 0.0,
                    ),
                    backgroundColor: const Color(0x1A4CAF50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Portfolio Overview Section
  Widget _buildPortfolioOverviewSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Icon(
                    Icons.bar_chart,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 24,
                  ),
                  const SizedBox(width: 5),
                  _buildSectionTitle(context,  'Portfolio Overview'),
                ],
              ),
              const SizedBox(height: 16),
              GridView(
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                ),
                shrinkWrap: true,
                scrollDirection: Axis.vertical,
                children: [
                  _buildMetricCard(context, 'Total Bitcoin', '2.45 BTC', Icons.trending_up_rounded, Colors.green),
                  _buildMetricCard(context, 'Total P/L', '-\$12,450', Icons.trending_down_rounded, Colors.red),
                  _buildMetricCard(context, 'Tax-Free Fiat', '\$45,230', Icons.attach_money_rounded, Colors.blue),
                  _buildMetricCard(context, 'Net Investment', '\$82,670', Icons.account_balance_wallet_rounded, Colors.orange),
                  _buildMetricCard(context, 'Current BTC Price', '\$43,250', Icons.currency_bitcoin_rounded, Colors.purple),
                  _buildMetricCard(context, 'Avg BTC Price', '\$38,920', Icons.timeline_rounded, Colors.teal),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Metric Card Widget
  Widget _buildMetricCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontFamily: 'Inter',
                    letterSpacing: 0.0,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: 'Inter Tight',
                letterSpacing: 0.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Connected Wallets Section
  Widget _buildConnectedWalletsSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.wallet,
                        color: Theme.of(context).colorScheme.onPrimary,
                        size: 24,
                      ),
                      const SizedBox(width: 5),
                      _buildSectionTitle(context, 'Connected Wallets'),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      print('Add Wallet Pressed');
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
              ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWalletCard(context, 'Primary Wallet', 'bc1q....3vx8k9', '₿ 0.2845', '\$11,234.50', '2 hours ago'),
                  _buildWalletCard(context, 'Savings Wallet', 'bc1q....7m2n4', '₿ 1.5000', '\$59,025.00', '5 days ago'),
                  _buildWalletCard(context, 'Trading Wallet', 'bc1q....9p6k2', '₿ 0.7523', '\$29,645.85', '1 day ago'),
                ].divide(const SizedBox(height: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Wallet Card Widget
  Widget _buildWalletCard(BuildContext context, String name, String address, String btcAmount, String usdAmount, String lastTransaction) {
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
                    name,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSecondary,
                      letterSpacing: 0.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Last transaction:',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontFamily: 'Inter',
                          letterSpacing: 0.0,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        lastTransaction,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                          letterSpacing: 0.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  btcAmount,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFamily: 'Inter Tight',
                    color: Theme.of(context).colorScheme.primary,
                    letterSpacing: 0.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  usdAmount,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    // color: Theme.of(context).colorScheme.secondaryText,
                    letterSpacing: 0.0,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Crypto Exchange Section
  Widget _buildCryptoExchangesSection(BuildContext context){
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
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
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
                  Row(
                    children: [
                      Icon(
                        Icons.currency_exchange,
                        color: Theme.of(context).colorScheme.onPrimary,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      _buildSectionTitle(context, 'Connected Exchanges'),
                    ],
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
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.0,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Connected since ${exchange['connectedSince']}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSecondary,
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
      ),
    );
  }

  Text _buildSectionTitle(BuildContext context, String title) {
    return Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFamily: 'Inter',
                        letterSpacing: 0.0,
                      ),
                    );
  }

  // Action Buttons Section
  Widget _buildActionButtonsSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          // color: Theme.of(context).colorScheme.secondaryBackground,
          boxShadow: [
            BoxShadow(
              blurRadius: 4,
              color: const Color(0x1A000000),
              offset: const Offset(0, 2),
              spreadRadius: 0,
            )
          ],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildActionButton(context, Icons.account_balance_wallet_rounded, 'Add Wallet'),
              _buildActionButton(context, Icons.refresh_rounded, 'Refresh Data'),
              _buildActionButton(context, Icons.summarize_rounded, 'Export Report'),
            ],
          ),
        ),
      ),
    );
  }

  // Action Button Widget
  Widget _buildActionButton(BuildContext context, IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            // color: Theme.of(context).colorScheme.info,
            size: 24,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontFamily: 'Inter',
            color: Theme.of(context).colorScheme.onPrimary,
            letterSpacing: 0.0,
          ),
        ),
      ],
    );
  }
}

// Extension for dividing widgets
extension Divide on List<Widget> {
  List<Widget> divide(Widget divider) {
    final List<Widget> dividedList = [];
    for (var i = 0; i < length; i++) {
      dividedList.add(this[i]);
      if (i != length - 1) {
        dividedList.add(divider);
      }
    }
    return dividedList;
  }
}