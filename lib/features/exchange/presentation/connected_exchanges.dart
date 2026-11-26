import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_state.dart';
import 'package:hodler/features/exchange/presentation/exchange_card_view.dart';
import 'package:hodler/l10n/app_localizations.dart';

class ConnectedExchanges extends StatelessWidget {
  const ConnectedExchanges({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ExchangeBloc, ExchangeState>(
      listener: (context, state) {
        if (state is ExchangeError) {
          getIt<NotificationService>().error(context, state.message);
        } else if (state is ExchangeConnected) {
          getIt<NotificationService>().success(
            context,
            l10n.exchangeConnectedSuccess,
          );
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
            return const SizedBox.shrink();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(
                  title: l10n.connectedExchanges,
                  icon: Icons.swap_horiz,
                ),
              ),
              const SizedBox(height: 8),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: exchanges.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) =>
                    ExchangeCardView(exchange: exchanges[i]),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
