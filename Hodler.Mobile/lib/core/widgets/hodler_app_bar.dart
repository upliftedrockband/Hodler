import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The frosted layer every glass app bar shares: a blur of whatever is behind
/// the bar, a translucent tint and a hairline closing its bottom edge.
///
/// Use it as `AppBar.flexibleSpace` on a bar whose own background is
/// transparent, and let the page opt into `extendBodyBehindAppBar` so there is
/// something for the blur to read.
Widget glassAppBarSurface(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  // Blurring a moving backdrop is the most expensive thing on a scrolling
  // screen. When the user asks for less motion (also the signal low-power
  // setups send), fall back to an opaque surface instead of dropping the bar.
  final reduceMotion =
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  // A frosted panel, not a tint: the bar keeps a mostly opaque surface of its
  // own so it reads as a layer above the page. A few percent of white over the
  // dark base is invisible and the bar looks transparent.
  final surface = DecoratedBox(
    decoration: BoxDecoration(
      color: reduceMotion
          ? (isDark ? AppThemes.bgDark : AppThemes.bgLight)
          : (isDark
                ? AppThemes.bgDark.withValues(alpha: 0.78)
                : AppThemes.bgLight.withValues(alpha: 0.88)),
      border: Border(bottom: BorderSide(color: AppThemes.hairline(context))),
    ),
    // `flexibleSpace` is laid out with loose constraints, and a childless
    // DecoratedBox collapses to zero under them: the tint would silently never
    // paint and the bar would look fully transparent. Expand it explicitly.
    child: const SizedBox.expand(),
  );

  if (reduceMotion) return surface;

  return ClipRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
      child: surface,
    ),
  );
}

/// The inset a page must apply inside its scroll view when it uses
/// `extendBodyBehindAppBar`, so its content starts below the glass bar and
/// still scrolls underneath it.
EdgeInsets glassAppBarInset(BuildContext context) =>
    EdgeInsets.only(top: MediaQuery.paddingOf(context).top + kToolbarHeight);

class HodlerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const HodlerAppBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppBar(
      // The bar's own colour stays transparent: the frosted layer below paints
      // the glass, and the page behind it must remain visible through it.
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      flexibleSpace: glassAppBarSurface(context),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        tooltip: l10n.back,
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        title.toUpperCase(),
        style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
          fontWeight: FontWeight.w500,
          letterSpacing: 1.44,
        ),
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
