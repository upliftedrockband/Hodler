import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/price_catalog_event.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/price_catalog_state.dart';
import '../application/portfolio/price_catalog_bloc.dart';

class PriceCatalogScreen extends StatelessWidget {
  const PriceCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (context) => PriceCatalogBloc()..add(ConnectToPriceCatalogHub()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.bitcoinPriceCatalog),
        ),
        body: BlocBuilder<PriceCatalogBloc, PriceCatalogState>(
          builder: (context, state) {
            final l10n = AppLocalizations.of(context)!;
            if (state is PriceCatalogLoading) {
              return Center(child: CircularProgressIndicator());
            } else if (state is PriceCatalogError) {
              return Center(child: Text(l10n.error(state.message)));
            } else if (state is PriceCatalogUpdated) {
              final priceCatalog = state.priceCatalog;
              return ListView.builder(
                itemCount: priceCatalog.catalog.length,
                itemBuilder: (context, index) {
                  final fiatAmount = priceCatalog.catalog[index];
                  return ListTile(
                    title: Text(fiatAmount.fiatCurrency.value),
                    subtitle: Text('${fiatAmount.amount}'),
                  );
                },
              );
            } else {
              return Center(child: Text(l10n.waitingForPriceUpdates));
            }
          },
        ),
      ),
    );
  }
}
