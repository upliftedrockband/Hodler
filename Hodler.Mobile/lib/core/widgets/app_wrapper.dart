import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/locale_bloc.dart';
import 'package:hodler/core/application/locale_event.dart';
import 'package:hodler/core/services/biometric/biometric_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/account_key.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/landing_entry.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/auth/domain/auth_error_mapper.dart';
import 'package:hodler/features/landing/presentation/landing_page.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_state.dart';
import 'package:hodler/features/server_selection/presentation/server_selection_page.dart';

import '../../features/auth/application/auth_bloc.dart';
import '../../features/auth/application/auth_event.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/biometric_lock_page.dart';
import '../../features/auth/presentation/login.dart';
import '../../features/auth/presentation/two_factor_challenge_page.dart';
import '../../features/dashboard/presentation/dashboard.dart';

class AppWrapper extends StatefulWidget {
  const AppWrapper({super.key});

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  final _biometricService = getIt<BiometricService>();

  bool _ready = false;
  Set<String> _enrolledAccountKeys = <String>{};
  bool _unlocked = false;

  /// On a standalone web build the public landing page is the first screen.
  /// Opening the app dismisses it and updates the address bar; the server
  /// screen offers a way back. `?app=1` (the PWA entry) skips it entirely.
  late bool _showLanding = !shouldOpenAppFromUrl();

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final enrolledAccountKeys = await _biometricService.enrolledAccountKeys();
    if (!mounted) return;
    setState(() {
      _enrolledAccountKeys = enrolledAccountKeys;
      _ready = true;
    });
  }

  Future<void> _reloadEnrollments() async {
    final enrolledAccountKeys = await _biometricService.enrolledAccountKeys();
    if (!mounted || setEquals(enrolledAccountKeys, _enrolledAccountKeys)) {
      return;
    }
    setState(() => _enrolledAccountKeys = enrolledAccountKeys);
  }

  /// A restored session is gated only when its account has a biometric
  /// enrollment. A fresh password login is never gated, and one account's
  /// enrollment can never unlock a different account.
  bool _shouldLock(AuthAuthenticated state) {
    if (!_ready || _unlocked) {
      return false;
    }
    return biometricEnrollmentMatches(
      enrolledAccountKeys: _enrolledAccountKeys,
      sessionAccountKey: state.accountKey,
      restored: state.restored,
    );
  }

  Future<void> _handleAuthChange(AuthState state) async {
    if (state is AuthError) {
      // The login page is rebuilt when AuthError is emitted, so its own
      // listener can miss the state. Notify from here, where the listener is
      // mounted for the whole auth flow.
      final notificationService = getIt<NotificationService>();
      notificationService.hideCurrentSnackBar(context);
      notificationService.error(
        context,
        localizedAuthError(context, state.message),
      );
    }
    if (state is AuthAuthenticated || state is AuthTwoFactorState) {
      getIt<NotificationService>().hideCurrentSnackBar(context);
    }
    if (state is AuthUnauthenticated || state is AuthError) {
      if (_unlocked && mounted) {
        setState(() => _unlocked = false);
      }
      await _reloadEnrollments();
      return;
    }
    if (state is AuthAuthenticated) {
      await _reloadEnrollments();
    }
  }

  /// The landing page belongs to the standalone web build only. The Android
  /// app opens setup directly, and a web build served by the Hodler API is
  /// already inside its own instance.
  bool _shouldShowLanding(BuildContext context) {
    if (!kIsWeb) return false;
    return !context.read<ServerBloc>().isEmbedded;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServerBloc, ServerState>(
      builder: (context, serverState) {
        if (serverState is ServerInitial || serverState is ServerLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (serverState is ServerUnconfigured || serverState is ServerError) {
          if (serverState is ServerUnconfigured && _shouldShowLanding(context)) {
            if (_showLanding) {
              return LandingPage(
                onOpenApp: () {
                  markAppEntryInUrl();
                  setState(() => _showLanding = false);
                },
                onLocaleSelected: (languageCode) {
                  context.read<LocaleBloc>().add(
                        ChangeLocale(languageCode: languageCode),
                      );
                },
              );
            }
            return ServerSelectionPage(
              onBack: () {
                markLandingEntryInUrl();
                setState(() => _showLanding = true);
              },
            );
          }
          return ServerSelectionPage();
        }
        return BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) => previous != current,
          listener: (context, state) => _handleAuthChange(state),
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (!_ready) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (state is AuthTwoFactorState) {
                return const TwoFactorChallengePage();
              }
              if (state is AuthAuthenticated) {
                if (_shouldLock(state)) {
                  return BiometricLockPage(
                    onUnlocked: () => setState(() => _unlocked = true),
                    onLogout: () => context.read<AuthBloc>().add(LogoutEvent()),
                  );
                }
                return const DashboardPage();
              }
              if (state is AuthUnauthenticated ||
                  state is AuthError ||
                  state is AuthSubmitting ||
                  state is AuthUserCreated) {
                // Keep the login form mounted while a login/registration is in
                // flight so its fields survive an error. Pop routes only when
                // the session is actually gone.
                if (state is AuthUnauthenticated || state is AuthError) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  });
                }
                return LoginPage();
              }
              return const Scaffold(body: Center(child: LoadingIndicator()));
            },
          ),
        );
      },
    );
  }
}
