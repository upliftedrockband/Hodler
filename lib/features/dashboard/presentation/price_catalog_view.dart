import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/price_catalog_event.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/price_catalog_state.dart';
import '../application/portfolio/price_catalog_bloc.dart';

class PriceCatalogScreen extends StatelessWidget {
  const PriceCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PriceCatalogBloc()..add(ConnectToPriceCatalogHub()),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Bitcoin Price Catalog'),
        ),
        body: BlocBuilder<PriceCatalogBloc, PriceCatalogState>(
          builder: (context, state) {
            if (state is PriceCatalogLoading) {
              return Center(child: CircularProgressIndicator());
            } else if (state is PriceCatalogError) {
              return Center(child: Text('Error: ${state.message}'));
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
              return Center(child: Text('Waiting for price updates...'));
            }
          },
        ),
      ),
    );
  }
}
