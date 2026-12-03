import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// App-wide "hide my figures" flag for shoulder-surfing privacy.
///
/// One instance serves every screen, so flipping the toggle on the dashboard
/// also masks the ledger, transaction details, wallets and exchanges. The mode
/// is session-scoped on purpose: a value hidden before handing the phone over
/// is shown again after a restart, so the app never looks broken to a user who
/// forgot the toggle was on.
class PrivacyCubit extends Cubit<bool> {
  PrivacyCubit() : super(false);

  void toggle() => emit(!state);

  void setHidden(bool hidden) {
    if (hidden != state) emit(hidden);
  }
}

/// The process-wide instance. Widgets read it directly instead of through a
/// `BlocProvider`, so trees built without dependency injection (widget tests,
/// previews) still render: they fall back to a detached instance that stays
/// unmasked.
PrivacyCubit get privacyCubit {
  final getIt = GetIt.instance;
  return getIt.isRegistered<PrivacyCubit>()
      ? getIt<PrivacyCubit>()
      : _detachedPrivacyCubit;
}

final PrivacyCubit _detachedPrivacyCubit = PrivacyCubit();

/// Rebuilds [builder] whenever the app-wide privacy mode flips, handing it the
/// current state so pages can pass it to the figures they render.
class PrivacyBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, bool valuesHidden) builder;

  const PrivacyBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrivacyCubit, bool>(
      bloc: privacyCubit,
      builder: (context, valuesHidden) => builder(context, valuesHidden),
    );
  }
}

/// App bar action that flips the app-wide privacy mode. Every screen that shows
/// portfolio figures carries one so the user never has to navigate back to the
/// dashboard to hide them.
class PrivacyToggleButton extends StatelessWidget {
  const PrivacyToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<PrivacyCubit, bool>(
      bloc: privacyCubit,
      builder: (context, valuesHidden) => IconButton(
        tooltip: valuesHidden ? l10n.showValues : l10n.hideValues,
        onPressed: privacyCubit.toggle,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, animation) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.85, end: 1).animate(curved),
                child: child,
              ),
            );
          },
          child: Icon(
            valuesHidden
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            key: ValueKey(valuesHidden),
          ),
        ),
      ),
    );
  }
}
