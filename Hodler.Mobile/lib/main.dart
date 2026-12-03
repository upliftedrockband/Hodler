import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_event.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/application/settings_event.dart';
import 'package:hodler/features/settings/application/settings_state.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/l10n/app_localizations.dart';

import 'core/application/locale_bloc.dart';
import 'core/application/locale_event.dart';
import 'core/application/locale_state.dart';
import 'core/models/supported_locale.dart';
import 'core/utils/dependency_injection.dart';
import 'core/utils/theme.dart';
import 'core/widgets/app_wrapper.dart';
import 'features/auth/application/auth_bloc.dart';
import 'features/auth/application/auth_event.dart';
import 'features/auth/application/auth_state.dart';
import 'features/dashboard/application/portfolio/portfolio_bloc.dart';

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
          create: (context) => getIt<ServerBloc>()..add(const LoadServerUri()),
        ),
        BlocProvider(
          create: (context) => getIt<AuthBloc>()..add(const CheckAuthEvent()),
        ),
        BlocProvider(create: (context) => getIt<PortfolioBloc>()),
        BlocProvider(create: (context) => getIt<ExchangeBloc>()),
        BlocProvider(create: (context) => getIt<TransactionBloc>()),
        BlocProvider(
          create: (context) =>
              getIt<SettingsBloc>()..add(const LoadCachedSettings()),
        ),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        // Settings require an authenticated session, so load them once auth
        // succeeds (both on startup and after an interactive login) instead of
        // firing the request before the token is available. Logout drops the
        // authenticated snapshot and falls back to the locally cached prefs.
        listener: (context, authState) {
          if (authState is AuthAuthenticated) {
            context.read<SettingsBloc>().add(const LoadSettings());
          } else if (authState is AuthUnauthenticated) {
            context.read<SettingsBloc>().add(const ResetSettings());
          }
        },
        child: BlocListener<SettingsBloc, SettingsState>(
          listener: (context, state) {
            if (state is SettingsLoaded) {
              context.read<LocaleBloc>().add(
                ChangeLocale(languageCode: state.languageCode),
              );
            } else if (state is SettingsCached) {
              context.read<LocaleBloc>().add(
                ChangeLocale(languageCode: state.languageCode),
              );
            }
          },
          child: BlocBuilder<LocaleBloc, LocaleState>(
            builder: (context, localeState) {
              final currentLocale = localeState is LocaleLoaded
                  ? localeState.locale
                  : SupportedLocale.defaultLocale.locale;
              return BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, settingsState) {
                  final themeMode = switch (settingsState) {
                    SettingsLoaded(:final themeMode) => themeMode,
                    SettingsCached(:final themeMode) => themeMode,
                    _ => ThemeMode.dark,
                  };
                  return MaterialApp(
                    home: const AppWrapper(),
                    debugShowCheckedModeBanner: false,
                    title: 'Hodler',
                    theme: AppThemes.lightTheme,
                    darkTheme: AppThemes.darkTheme,
                    themeMode: themeMode,
                    locale: currentLocale,
                    localizationsDelegates: const [
                      AppLocalizations.delegate,
                      GlobalMaterialLocalizations.delegate,
                      GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    supportedLocales: SupportedLocale.supportedLocales,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
