import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/wallets/presentation/wallet_card_view.dart';
import 'package:hodler/l10n/app_localizations.dart';

class ConnectedWallets extends StatefulWidget {
  const ConnectedWallets({super.key});

  @override
  State<ConnectedWallets> createState() => _ConnectedWalletsState();
}

class _ConnectedWalletsState extends State<ConnectedWallets> {
  List<dynamic>? _wallets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: (context, state) {
        if (state is WalletsError) {
          getIt<NotificationService>().error(context, state.message);
        }
      },
      child: BlocBuilder<PortfolioBloc, PortfolioState>(
        buildWhen: (prev, curr) {
          if (curr is WalletsLoaded) _wallets = curr.wallets;
          return true;
        },
        builder: (context, state) {
          if (state is WalletsLoaded) _wallets = state.wallets;
          if (_wallets == null && state is WalletsLoading) {
            return const LoadingIndicator();
          }
          final wallets = _wallets;
          if (wallets == null || wallets.isEmpty) {
            return const SizedBox.shrink();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(
                  title: l10n.connectedWallets,
                  icon: Icons.wallet,
                ),
              ),
              const SizedBox(height: 8),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: wallets.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => WalletCardView(wallet: wallets[i]),
              ),
            ],
          );
        },
      ),
    );
  }
}
