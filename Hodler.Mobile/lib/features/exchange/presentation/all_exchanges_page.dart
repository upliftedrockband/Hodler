import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/application/exchange_state.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/exchange/presentation/connected_exchanges.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Every connected exchange, reached from the dashboard's "See all".
///
/// Mirrors [AllWalletsPage]: the dashboard caps its source area at three rows,
/// and this page shares [ConnectedExchanges] so disconnecting behaves the same
/// on both surfaces.
class AllExchangesPage extends StatefulWidget {
  /// The exchanges the dashboard had loaded, used for the first paint.
  final List<ExchangeDto> exchanges;

  const AllExchangesPage({super.key, required this.exchanges});

  @override
  State<AllExchangesPage> createState() => _AllExchangesPageState();
}

class _AllExchangesPageState extends State<AllExchangesPage> {
  late List<ExchangeDto> _exchanges;

  @override
  void initState() {
    super.initState();
    _exchanges = List.of(widget.exchanges);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;

    return BlocListener<ExchangeBloc, ExchangeState>(
      listenWhen: (previous, current) => current is ExchangesLoaded,
      listener: (context, state) {
        if (state is ExchangesLoaded) {
          setState(() => _exchanges = state.exchanges);
        }
      },
      child: PrivacyBuilder(
        builder: (context, valuesHidden) => Scaffold(
          extendBodyBehindAppBar: true,
          appBar: HodlerAppBar(
            title: l10n.connectedExchanges,
            actions: const [PrivacyToggleButton()],
          ),
          body: ListView(
            padding: glassAppBarInset(
              context,
            ).add(const EdgeInsets.only(top: 8, bottom: 32)),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          l10n.insightsAllExchangesHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            height: 1.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_exchanges.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            l10n.noExchangesConnected,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        )
                      else
                        ConnectedExchanges(
                          exchanges: _exchanges,
                          onDisconnect: _disconnect,
                          showHeader: false,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Removes the row in the same frame as the dismissal, then lets the bloc
  /// reload the portfolio so the dashboard agrees.
  void _disconnect(ExchangeDto exchange, bool removeTransactions) {
    setState(() {
      _exchanges = [
        for (final candidate in _exchanges)
          if (candidate.id != exchange.id) candidate,
      ];
    });
    context.read<ExchangeBloc>().add(
      DisconnectExchange(exchange.cryptoExchangeId, removeTransactions),
    );
  }
}
