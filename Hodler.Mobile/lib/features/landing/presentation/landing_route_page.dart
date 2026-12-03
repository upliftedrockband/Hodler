import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/locale_bloc.dart';
import 'package:hodler/core/application/locale_event.dart';
import 'package:hodler/core/utils/app_routes.dart';
import 'package:hodler/core/utils/landing_entry.dart';
import 'package:hodler/features/landing/presentation/landing_page.dart';

/// Route target for `/home`.
///
/// The landing page is a browser address as well as an in-app route, so the
/// "Open Hodler" action has to leave the landing route behind: pop back when
/// the dashboard is underneath, or replace the initial route with the app.
class LandingRoutePage extends StatelessWidget {
  const LandingRoutePage({super.key});

  @override
  Widget build(BuildContext context) {
    return LandingPage(
      onOpenApp: () {
        markAppEntryInUrl();
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          navigator.pushReplacementNamed(AppRoutes.entry);
        }
      },
      onLocaleSelected: (languageCode) => context.read<LocaleBloc>().add(
        ChangeLocale(languageCode: languageCode),
      ),
    );
  }
}
