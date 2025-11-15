import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';
import 'package:identity_demo/core/services/notification_service.dart';
import 'package:identity_demo/core/utils/dependency_injection.dart';
import 'package:identity_demo/core/widgets/loading_indicator.dart';
import 'package:identity_demo/core/widgets/responsive_max_width.dart';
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
    final l10n = AppLocalizations.of(context)!;
    
    final emptyExchangesView = ResponsiveMaxWidth(
      child: Column(
        children: [
          SectionHeader(
              title: l10n.connectedExchanges, icon: Icons.swap_horiz),
          Gaps.gap16,
          Icon(Icons.account_balance,
              size: 80, color: Theme.of(context).colorScheme.tertiary),
          Gaps.gap16,
          Text(l10n.noExchangesConnected,
              style: const TextStyle(fontSize: 18)),
          Gaps.gap8,
          Text(
            l10n.connectExchangeToSync,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Gaps.gap16,
          _buildConnectExchangeButton(context),
        ],
      ),
    );

    return BlocConsumer<ExchangeBloc, ExchangeState>(
      listener: (context, state) {
        if (state is ExchangeError) {
          notificationService.error(context, state.message);
        } else if (state is ExchangeConnected) {
          notificationService.success(
              context, l10n.exchangeConnectedSuccess);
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
        } else if (state is ExchangesLoaded) {
          final exchanges = state.exchanges;
          if (exchanges.isEmpty) {
            return emptyExchangesView;
          }
          return ResponsiveMaxWidth(
            child: Column(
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
                Gaps.gap16,
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: exchanges.length,
                  separatorBuilder: (_, __) => Gaps.gap12,
                  itemBuilder: (context, i) =>
                      ExchangeCardView(exchange: exchanges[i]),
                ),
              ],
            ),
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
          borderRadius: BorderRadius.circular(UiConstants.radiusLg),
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
