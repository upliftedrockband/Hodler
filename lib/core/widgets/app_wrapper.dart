import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/biometric/biometric_service.dart';
import 'package:hodler/core/services/token_storage_service.dart';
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
  final _tokenStorage = getIt<TokenStorageService>();

  bool _ready = false;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final enabled = await _biometricService.isEnabled();
    // If the authenticator disappeared (all fingerprints removed, insecure
    // context, ...) do not trap the user behind an unlock they cannot pass.
    final canLock = enabled && await _biometricService.isSupported();
    final token = await _tokenStorage.getAccessToken();
    final hasSession = token != null && token.isNotEmpty;
    if (!mounted) return;
    setState(() {
      // Only a restored session needs unlocking; a fresh interactive login
      // happens after the lock has already been cleared.
      _locked = canLock && hasSession;
      _ready = true;
    });
  }

  void _handleAuthChange(AuthState state) {
    if ((state is AuthUnauthenticated || state is AuthError) && _locked) {
      setState(() => _locked = false);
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
                if (_locked) {
                  return BiometricLockPage(
                    onUnlocked: () => setState(() => _locked = false),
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
