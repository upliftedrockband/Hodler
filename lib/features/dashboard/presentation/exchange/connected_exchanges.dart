import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/services/notification_service.dart';
import 'package:identity_demo/core/utils/dependency_injection.dart';
import 'package:identity_demo/core/widgets/loading_indicator.dart';
import 'package:identity_demo/core/widgets/section_header.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_event.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_state.dart';
import 'package:identity_demo/features/dashboard/presentation/exchange/exchange_card_view.dart';
import 'package:identity_demo/features/dashboard/presentation/exchange/exchange_connection_wizard.dart';

class ConnectedExchanges extends StatefulWidget {
  const ConnectedExchanges({super.key});

  @override
  State<ConnectedExchanges> createState() => _ConnectedExchangesState();
}

class _ConnectedExchangesState extends State<ConnectedExchanges> {
  final notificationService = getIt<NotificationService>();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ExchangeBloc, ExchangeState>(
      listener: (context, state) {
        if (state is ExchangeError) {
          notificationService.error(context, state.message);
        } else if (state is ExchangeConnected) {
          notificationService.success(
              context, 'Exchange connected successfully!');
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      buildWhen: (prev, curr) =>
          curr is ExchangesLoading ||
          curr is ExchangesLoaded ||
          curr is ExchangeError ||
          curr is ExchangeInitial,
      builder: (context, state) {
        if (state is ExchangesLoading) {
          return const LoadingIndicator();
        } else if (state is ExchangeError && state is! ExchangesLoaded) {
          return Column(
            children: [
              const SectionHeader(
                  title: 'Connected Exchanges', icon: Icons.swap_horiz),
              const SizedBox(height: 16),
              Text(state.message, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              _buildConnectExchangeButton(context),
            ],
          );
        } else if (state is ExchangesLoaded) {
          final exchanges = state.exchanges;
          if (exchanges.isEmpty) {
            return Column(
              children: [
                const SectionHeader(
                    title: 'Connected Exchanges', icon: Icons.swap_horiz),
                const SizedBox(height: 16),
                Icon(Icons.account_balance,
                    size: 80, color: Theme.of(context).colorScheme.tertiary),
                const SizedBox(height: 16),
                const Text('No exchanges connected yet.',
                    style: TextStyle(fontSize: 18)),
                const SizedBox(height: 8),
                const Text(
                  'Connect an exchange to automatically sync your transactions!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                _buildConnectExchangeButton(context),
              ],
            );
          }
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SectionHeader(
                    title: 'Connected Exchanges',
                    icon: Icons.swap_horiz,
                  ),
                  _buildConnectExchangeButton(context),
                ],
              ),
              const SizedBox(height: 16),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: exchanges.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) =>
                    ExchangeCardView(exchange: exchanges[i]),
              ),
            ],
          );
        }
        // Default fallback
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildConnectExchangeButton(BuildContext context) {
    return IconButton(
      onPressed: _onConnectExchange,
      icon: const Icon(Icons.add_rounded),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  void _onConnectExchange() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ExchangeConnectionWizard(
        onConnect: (exchangeType, apiKey, secret) {
          context.read<ExchangeBloc>().add(ConnectExchange(
                cryptoExchangeId: exchangeType,
                apiKey: apiKey,
                secret: secret,
              ));
        },
      ),
    );
  }
}
