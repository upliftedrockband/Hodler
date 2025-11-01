import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:identity_demo/features/transactions/application/transaction_bloc.dart';

import 'core/utils/dependency_injection.dart';
import 'core/utils/theme.dart';
import 'core/widgets/app_wrapper.dart';
import 'features/auth/application/auth_bloc.dart';
import 'features/auth/application/auth_event.dart';
import 'features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'features/dashboard/application/portfolio/portfolio_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await registerServices();
  runApp(const HodlerApp());
}

class HodlerApp extends StatelessWidget {
  const HodlerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<AuthBloc>()..add(CheckAuthEvent()),
        ),
        BlocProvider(
          create: (context) => getIt<PortfolioBloc>()
            ..add(const LoadPortfolioChart())
            ..add(const LoadPortfolioSummary())
            ..add(const LoadConnectedWallets()),
        ),
        BlocProvider(
          create: (context) => getIt<ExchangeBloc>(),
        ),
        BlocProvider(
          create: (context) => getIt<TransactionBloc>(),
        ),
      ],
      child: MaterialApp(
        home: AppWrapper(),
        debugShowCheckedModeBanner: false,
        title: 'Hodler',
        theme: AppThemes.lightTheme,
        darkTheme: AppThemes.darkTheme,
        themeMode: ThemeMode.dark,
      ),
    );
  }
}
