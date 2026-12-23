import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hodler/core/models/supported_locale.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/landing/presentation/landing_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The landing page on its own, for the static promotion site
/// (www.hodlerapp.eu and GitHub Pages).
///
/// There is no Hodler API behind this build: no server selection, no auth,
/// no dependency injection. The page therefore runs without an "Open Hodler"
/// action and leads to the distribution section instead, and the donation
/// dialog finds no price service, so it simply leaves its fiat presets out.
class LandingSiteApp extends StatefulWidget {
  const LandingSiteApp({super.key, this.initialLocale});

  /// Overrides the locale picked from the address and the browser; used by
  /// tests.
  final Locale? initialLocale;

  /// `?lang=de` wins so a shared link opens in the language it was shared
  /// in; otherwise the browser's first supported language, then English.
  static Locale resolveInitialLocale({
    Uri? address,
    List<Locale>? preferred,
  }) {
    final requested = (address ?? Uri.base).queryParameters['lang'];
    if (requested != null) {
      final match = SupportedLocale.fromCode(requested.toLowerCase());
      if (match != null) return match.locale;
    }
    for (final locale in preferred ?? PlatformDispatcher.instance.locales) {
      final match = SupportedLocale.fromLocale(locale);
      if (match != null) return match.locale;
    }
    return SupportedLocale.defaultLocale.locale;
  }

  @override
  State<LandingSiteApp> createState() => _LandingSiteAppState();
}

class _LandingSiteAppState extends State<LandingSiteApp> {
  late Locale _locale =
      widget.initialLocale ?? LandingSiteApp.resolveInitialLocale();

  void _selectLocale(String code) {
    final match = SupportedLocale.fromCode(code);
    if (match == null || match.locale == _locale) return;
    setState(() => _locale = match.locale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hodler',
      theme: AppThemes.darkTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: ThemeMode.dark,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: SupportedLocale.supportedLocales,
      home: LandingPage(onOpenApp: null, onLocaleSelected: _selectLocale),
    );
  }
}
