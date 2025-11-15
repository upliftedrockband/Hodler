import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:identity_demo/features/transactions/application/transaction_bloc.dart';

import 'core/application/locale_bloc.dart';
import 'core/application/locale_event.dart';
import 'core/application/locale_state.dart';
import 'core/utils/dependency_injection.dart';
import 'core/utils/theme.dart';
import 'core/widgets/app_wrapper.dart';
import 'features/auth/application/auth_bloc.dart';
import 'features/auth/application/auth_event.dart';
import 'features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
          create: (context) => getIt<LocaleBloc>()..add(const LoadLocale()),
        ),
        BlocProvider(
          create: (context) => getIt<AuthBloc>()..add(CheckAuthEvent()),
        ),
        BlocProvider(
          create: (context) => getIt<PortfolioBloc>(),
        ),
        BlocProvider(
          create: (context) => getIt<ExchangeBloc>(),
        ),
        BlocProvider(
          create: (context) => getIt<TransactionBloc>(),
        ),
      ],
      child: BlocBuilder<LocaleBloc, LocaleState>(
        builder: (context, localeState) {
          Locale currentLocale = const Locale('en');
          if (localeState is LocaleLoaded) {
            currentLocale = localeState.locale;
          }

          return MaterialApp(
            home: AppWrapper(),
            debugShowCheckedModeBanner: false,
            title: 'Hodler',
            theme: AppThemes.lightTheme,
            darkTheme: AppThemes.darkTheme,
            themeMode: ThemeMode.dark,
            locale: currentLocale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'), // English
              Locale('de'), // German
              Locale('es'), // Spanish
              Locale('fa'), // Persian
              Locale('ar'), // Arabic
            ],
          );
        },
      ),
    );
  }
}
