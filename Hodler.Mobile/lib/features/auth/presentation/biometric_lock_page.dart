import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/services/biometric/biometric_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_logo.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Shown after the stored session has been restored when the user opted in to
/// biometric unlock. The dashboard stays hidden until the local check succeeds.
class BiometricLockPage extends StatefulWidget {
  const BiometricLockPage({
    super.key,
    required this.onUnlocked,
    required this.onLogout,
  });

  final VoidCallback onUnlocked;
  final VoidCallback onLogout;

  @override
  State<BiometricLockPage> createState() => _BiometricLockPageState();
}

class _BiometricLockPageState extends State<BiometricLockPage> {
  final _biometricService = getIt<BiometricService>();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // On mobile the prompt can run without a user gesture; browsers require one
    // for WebAuthn, so the web build waits for the unlock button instead.
    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
  }

  Future<void> _unlock({bool userInitiated = false}) async {
    if (_busy || !mounted) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context)!;
    final success = await _biometricService.authenticate(
      reason: l10n.biometricUnlockReason,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (success) {
      widget.onUnlocked();
    } else if (userInitiated) {
      getIt<NotificationService>().error(context, l10n.biometricLoginFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1A1A1A),
              const Color(0xFF0D0D0D),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const HodlerLogoStacked(),
                    const SizedBox(height: 40),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: context.glassCard,
                          child: Column(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: AppThemes.primary.withValues(
                                    alpha: 0.15,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.fingerprint,
                                  color: AppThemes.primary,
                                  size: 40,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                l10n.biometricUnlockTitle,
                                style: context.theme.textTheme.titleLarge,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.biometricUnlockReason,
                                style: context.theme.textTheme.bodyMedium
                                    ?.copyWith(color: AppThemes.textMutedDark),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _busy
                                      ? null
                                      : () => _unlock(userInitiated: true),
                                  icon: _busy
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.fingerprint),
                                  label: Text(l10n.biometricUnlockButton),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextButton(
                      onPressed: _busy ? null : widget.onLogout,
                      child: Text(l10n.logout),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
