import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/widgets/hodler_logo.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The dashboard app bar brand: the mark beside the product name.
///
/// On a web build the lockup doubles as the way back to the public landing
/// page, so a self-hosted instance keeps its front door reachable after
/// sign-in. Android has no landing surface and renders the plain lockup.
class DashboardBrand extends StatelessWidget {
  const DashboardBrand({super.key, this.onOpenLanding});

  /// Opens the landing page. Null when the surface has no landing page.
  final VoidCallback? onOpenLanding;

  @override
  Widget build(BuildContext context) {
    const brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HodlerLogoMark(size: 28),
        SizedBox(width: 8),
        Text('Hodler'),
      ],
    );

    final onTap = onOpenLanding;
    if (onTap == null) return brand;

    return Tooltip(
      message: AppLocalizations.of(context)!.openLandingPage,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radii.md),
        // Horizontal padding is only there to keep the tap target honest; the
        // app bar's title spacing is reduced by the same amount so the mark
        // stays on its optical line.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: brand,
        ),
      ),
    );
  }
}
