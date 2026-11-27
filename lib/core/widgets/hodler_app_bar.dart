import 'package:flutter/material.dart';
import 'package:hodler/l10n/app_localizations.dart';

class HodlerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const HodlerAppBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppBar(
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
