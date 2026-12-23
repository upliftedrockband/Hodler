import 'package:flutter/material.dart';
import 'package:hodler/core/utils/url_strategy.dart';
import 'package:hodler/features/landing/presentation/landing_site_app.dart';

/// Entry point of the static promotion site: the public landing page without
/// the app behind it. Built by `tool/build_landing_site.sh` and published by
/// `.github/workflows/landing-site.yml`; the self-hosted image keeps using
/// `lib/main.dart`.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrlStrategy();
  runApp(const LandingSiteApp());
}
