import 'package:flutter_web_plugins/url_strategy.dart';

/// Uses clean paths (`/home`) instead of hash routes (`/#/home`) so the landing
/// page has a shareable address and a reload keeps the visitor where they were.
void configureUrlStrategy() => usePathUrlStrategy();
