import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/biometric/biometric_service.dart';
import 'package:hodler/core/utils/account_key.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_state.dart';
import 'package:hodler/features/server_selection/presentation/server_selection_page.dart';

import '../../features/auth/application/auth_bloc.dart';
import '../../features/auth/application/auth_event.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/biometric_lock_page.dart';
import '../../features/auth/presentation/login.dart';
import '../../features/dashboard/presentation/dashboard.dart';

class AppWrapper extends StatefulWidget {
  const AppWrapper({super.key});

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  final _biometricService = getIt<BiometricService>();

  bool _ready = false;
  String? _boundAccountKey;
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final boundAccountKey = await _biometricService.boundAccountKey();
    if (!mounted) return;
    setState(() {
      _boundAccountKey = boundAccountKey;
      _ready = true;
    });
  }

  /// A restored session is gated only when the biometric enrolment belongs to
  /// the same account. A fresh password login is never gated, and a different
  /// account can never be unlocked by the previous owner's enrolment.
  bool _shouldLock(AuthAuthenticated state) {
    if (!_ready || _unlocked) {
      return false;
    }
    return biometricEnrollmentMatches(
      boundAccountKey: _boundAccountKey,
      sessionAccountKey: state.accountKey,
      restored: state.restored,
    );
  }

  void _handleAuthChange(AuthState state) {
    if ((state is AuthUnauthenticated || state is AuthError) && _unlocked) {
      setState(() => _unlocked = false);
    }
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
          return ServerSelectionPage();
        }
        return BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              current is AuthUnauthenticated || current is AuthError,
          listener: (context, state) => _handleAuthChange(state),
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (!_ready) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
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
              if (state is AuthUnauthenticated || state is AuthError) {
                // Pop all routes to prevent back-navigation to authenticated
                // pages.
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                });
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
