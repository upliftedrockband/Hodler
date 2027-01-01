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
import 'package:hodler/core/utils/landing_start.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/auth/domain/auth_error_mapper.dart';
import 'package:hodler/features/landing/presentation/landing_page.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_state.dart';
import 'package:hodler/features/server_selection/presentation/server_selection_page.dart';

import '../../features/auth/application/auth_bloc.dart';
import '../../features/auth/application/auth_event.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/auth_offline_page.dart';
import '../../features/auth/presentation/biometric_lock_page.dart';
import '../../features/auth/presentation/login.dart';
import '../../features/auth/presentation/password_change_required_page.dart';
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

  /// On web the public landing page is the front door for visitors without a
  /// session. `/home` always opens it; the bare app entry opens it unless the
  /// address asks for the app (`?app=1`, used by the PWA). An authenticated
  /// session on the app entry goes straight to the dashboard.
  late final bool _explicitLanding = kIsWeb && isLandingRoute();
  late bool _showLanding = shouldStartOnLanding(
    isWeb: kIsWeb,
    onLandingRoute: _explicitLanding,
    appRequested: shouldOpenAppFromUrl(),
  );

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
        state.serverMessage ?? localizedAuthError(context, state.message),
      );
    }
    if (state is AuthAuthenticated ||
        state is AuthTwoFactorState ||
        state is AuthPasswordChangeState ||
        state is AuthConnectionFailure) {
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

  /// The landing page belongs to web. The Android app opens setup directly.
  bool get _landingAvailable => kIsWeb;

  void _openApp() {
    markAppEntryInUrl();
    setState(() => _showLanding = false);
  }

  void _returnToLanding() {
    markLandingEntryInUrl();
    setState(() => _showLanding = true);
  }

  /// Keeps the address bar on `/home` while the landing page is displayed.
  /// Scheduled after the frame because it mutates browser history.
  void _syncLandingUrl() {
    if (!kIsWeb || isLandingRoute()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _showLanding) markLandingEntryInUrl();
    });
  }

  Widget _buildLanding() {
    _syncLandingUrl();
    return LandingPage(
      onOpenApp: _openApp,
      onLocaleSelected: (languageCode) {
        context.read<LocaleBloc>().add(
          ChangeLocale(languageCode: languageCode),
        );
      },
    );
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
          if (serverState is ServerUnconfigured && _landingAvailable) {
            if (_showLanding) {
              return _buildLanding();
            }
            return ServerSelectionPage(onBack: _returnToLanding);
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
              if (state is AuthPasswordChangeState) {
                return const PasswordChangeRequiredPage();
              }
              if (state is AuthConnectionFailure) {
                if (_landingAvailable && _showLanding) {
                  return _buildLanding();
                }
                return AuthOfflinePage(messageKey: state.messageKey);
              }
              if (state is AuthAuthenticated) {
                // An explicit `/home` visit keeps the public page, even with a
                // restored session; opening the app from there shows it.
                if (_explicitLanding && _showLanding) {
                  return _buildLanding();
                }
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
                  if (_landingAvailable && _showLanding) {
                    return _buildLanding();
                  }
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
