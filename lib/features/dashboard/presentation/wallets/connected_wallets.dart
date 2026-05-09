import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/core/widgets/responsive_max_width.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/presentation/wallets/wallet_card_view.dart';
import 'package:hodler/l10n/app_localizations.dart';

class ConnectedWallets extends StatelessWidget {
  const ConnectedWallets({super.key});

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
        buildWhen: (prev, curr) =>
            curr is WalletsLoading ||
            curr is WalletsLoaded ||
            curr is WalletsError,
        builder: (context, state) {
          if (state is WalletsLoading) {
            return const LoadingIndicator();
          }
          final wallets = state is WalletsLoaded ? state.wallets : <dynamic>[];
          if (wallets.isEmpty) {
            return const SizedBox.shrink();
          }
          return ResponsiveMaxWidth(
            child: Column(
              children: [
                SectionHeader(
                    title: l10n.connectedWallets, icon: Icons.wallet),
                Gaps.gap16,
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: wallets.length,
                  separatorBuilder: (_, __) => Gaps.gap12,
                  itemBuilder: (context, i) =>
                      WalletCardView(wallet: wallets[i]),
                ),
                Gaps.gap16
              ],
            ),
          );
        },
      ),
    );
  }
}
