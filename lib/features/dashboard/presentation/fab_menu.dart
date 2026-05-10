import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

class DashboardFab extends StatefulWidget {
  final VoidCallback? onWalletTap;
  final VoidCallback? onExchangeTap;

  const DashboardFab({
    super.key,
    this.onWalletTap,
    this.onExchangeTap,
  });

  @override
  State<DashboardFab> createState() => _DashboardFabState();
}

class _DashboardFabState extends State<DashboardFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fabController,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizeTransition(
              sizeFactor: _fabController,
              axisAlignment: 1.0,
              child: _fabAction(
                icon: Icons.account_balance,
                label: AppLocalizations.of(context)!.exchange,
                onTap: () {
                  _fabController.reverse();
                  widget.onExchangeTap?.call();
                },
              ),
            ),
            const SizedBox(height: 10),
            SizeTransition(
              sizeFactor: _fabController,
              axisAlignment: 1.0,
              child: _fabAction(
                icon: Icons.wallet,
                label: AppLocalizations.of(context)!.wallet,
                onTap: () {
                  _fabController.reverse();
                  widget.onWalletTap?.call();
                },
              ),
            ),
            const SizedBox(height: 12),
            FloatingActionButton(
              onPressed: () {
                if (_fabController.isCompleted) {
                  _fabController.reverse();
                } else {
                  _fabController.forward();
                }
              },
              child: Transform.rotate(
                angle: _fabController.value * 0.75,
                child: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _fabAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: context.brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.08),
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 18, color: AppThemes.primary),
            const SizedBox(width: 8),
            Text(label, style: context.theme.textTheme.titleSmall),
          ]),
        ),
      ),
    );
  }
}
