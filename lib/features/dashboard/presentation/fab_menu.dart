import 'dart:math' as math;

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
  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      curve: Curves.fastOutSlowIn,
      reverseCurve: Curves.easeOutQuad,
      parent: _controller,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _open = !_open;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = _open ? 1 : 0;
        return;
      }
      if (_open) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        alignment: AlignmentDirectional.bottomEnd,
        clipBehavior: Clip.none,
        children: [
          _buildTapToCloseFab(),
          ..._buildExpandingActionButtons(),
          _buildTapToOpenFab(),
        ],
      ),
    );
  }

  Widget _buildTapToCloseFab() {
    return SizedBox(
      width: 56,
      height: 56,
      child: Center(
        child: Material(
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          elevation: 4,
          color: AppThemes.primary,
          child: InkWell(
            onTap: _toggle,
            child: Tooltip(
              message: AppLocalizations.of(context)!.close,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.close,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildExpandingActionButtons() {
    final l10n = AppLocalizations.of(context)!;
    return [
      _ExpandingActionButton(
        directionInDegrees: 0.0,
        maxDistance: 112,
        progress: _expandAnimation,
        child: _fabAction(
          icon: Icons.wallet,
          label: l10n.wallet,
          onTap: () {
            _toggle();
            widget.onWalletTap?.call();
          },
        ),
      ),
      _ExpandingActionButton(
        directionInDegrees: 90.0,
        maxDistance: 112,
        progress: _expandAnimation,
        child: _fabAction(
          icon: Icons.account_balance,
          label: l10n.exchange,
          onTap: () {
            _toggle();
            widget.onExchangeTap?.call();
          },
        ),
      ),
    ];
  }

  Widget _buildTapToOpenFab() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    const animation = Duration(milliseconds: 250);
    final duration = reduceMotion ? Duration.zero : animation;
    return IgnorePointer(
      ignoring: _open,
      child: AnimatedContainer(
        transformAlignment: Alignment.center,
        transform: Matrix4.diagonal3Values(
          _open ? 0.7 : 1.0,
          _open ? 0.7 : 1.0,
          1.0,
        ),
        duration: duration,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
        child: AnimatedOpacity(
          opacity: _open ? 0.0 : 1.0,
          curve: const Interval(0.25, 1.0, curve: Curves.easeInOut),
          duration: duration,
          child: FloatingActionButton(
            tooltip: AppLocalizations.of(context)!.connect,
            onPressed: _toggle,
            child: AnimatedBuilder(
              animation: _expandAnimation,
              builder: (context, child) => Transform.rotate(
                angle: _expandAnimation.value * 0.75,
                child: child,
              ),
              child: const Icon(Icons.add_rounded),
            ),
          ),
        ),
      ),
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
            color: AppThemes.primaryDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.12 * 2)
                  : Colors.black.withValues(alpha: 0.08 * 2),
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 18, color: AppThemes.onAccent),
            const SizedBox(width: 8),
            Text(label,
                style: context.theme.textTheme.titleSmall
                    ?.copyWith(color: AppThemes.onAccent)),
          ]),
        ),
      ),
    );
  }
}

class _ExpandingActionButton extends StatelessWidget {
  const _ExpandingActionButton({
    required this.directionInDegrees,
    required this.maxDistance,
    required this.progress,
    required this.child,
  });

  final double directionInDegrees;
  final double maxDistance;
  final Animation<double> progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final offset = Offset.fromDirection(
          directionInDegrees * (math.pi / 180.0),
          progress.value * maxDistance,
        );
        return PositionedDirectional(
          end: 4.0 + offset.dx,
          bottom: 4.0 + offset.dy,
          child: child!,
        );
      },
      child: FadeTransition(opacity: progress, child: child),
    );
  }
}
