import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_action_button.dart';
import 'package:hodler/features/wallets/data/wallet_connect_service.dart';
import 'package:hodler/features/wallets/domain/wallet_connect_result.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

enum _WalletConnectPhase { preparing, awaitingApproval, error }

class WalletConnectSheet extends StatefulWidget {
  const WalletConnectSheet({super.key, required this.service});

  final WalletConnectClient service;

  @override
  State<WalletConnectSheet> createState() => _WalletConnectSheetState();
}

class _WalletConnectSheetState extends State<WalletConnectSheet> {
  _WalletConnectPhase _phase = _WalletConnectPhase.preparing;
  WalletConnectRequest? _request;
  String? _uri;
  WalletConnectFailure? _failure;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    if (!_finished) {
      unawaited(_request?.cancel() ?? Future<void>.value());
    }
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _phase = _WalletConnectPhase.preparing;
      _failure = null;
      _uri = null;
      _request = null;
    });

    try {
      final request = await widget.service.createConnection();
      if (!mounted) {
        unawaited(request.cancel());
        return;
      }
      setState(() {
        _request = request;
        _uri = request.uri;
        _phase = _WalletConnectPhase.awaitingApproval;
      });

      final result = await request.result;
      if (!mounted) return;
      _finished = true;
      Navigator.of(context).pop<WalletConnectResult>(result);
    } on WalletConnectException catch (error) {
      if (!mounted) return;
      setState(() {
        _phase = _WalletConnectPhase.error;
        _failure = error.failure;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _phase = _WalletConnectPhase.error;
        _failure = WalletConnectFailure.unavailable;
      });
    }
  }

  Future<void> _copyLink() async {
    final uri = _uri;
    if (uri == null) return;
    await Clipboard.setData(ClipboardData(text: uri));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.walletConnectLinkCopied),
      ),
    );
  }

  Future<void> _openWallet() async {
    final uri = _uri;
    if (uri == null) return;
    try {
      final opened = await launchUrl(
        Uri.parse(uri),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) _showOpenWalletFailure();
    } catch (_) {
      _showOpenWalletFailure();
    }
  }

  void _showOpenWalletFailure() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.walletConnectOpenWalletFailed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
        decoration: context.glassBottomSheet,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(l10n.walletConnect, style: theme.textTheme.titleLarge),
                    const Spacer(),
                    IconButton(
                      tooltip: l10n.close,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_phase == _WalletConnectPhase.preparing)
                  _buildPreparing(context, l10n, theme)
                else if (_phase == _WalletConnectPhase.awaitingApproval)
                  _buildScan(context, l10n, theme)
                else
                  _buildError(context, l10n, theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreparing(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(l10n.walletConnectPreparing, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildScan(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final uri = _uri;
    if (uri == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.walletConnectScanTitle,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.walletConnectScanBody,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Center(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(context.radii.md),
            ),
            child: QrImageView(
              data: uri,
              version: QrVersions.auto,
              size: 220,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: Colors.black,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Colors.black,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(l10n.walletConnectWaiting, style: theme.textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 16),
        if (!kIsWeb)
          HodlerActionButton(
            text: l10n.walletConnectOpenWallet,
            icon: Icons.open_in_new,
            isPrimary: true,
            onPressed: _openWallet,
          ),
        HodlerActionButton(
          text: l10n.walletConnectCopyLink,
          icon: Icons.copy,
          onPressed: _copyLink,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.walletConnectPrivacyNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildError(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final failure = _failure ?? WalletConnectFailure.unavailable;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.link_off, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            _failureMessage(l10n, failure),
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (failure != WalletConnectFailure.notConfigured)
            HodlerActionButton(
              text: l10n.walletConnectRetry,
              icon: Icons.refresh,
              isPrimary: true,
              onPressed: _start,
            ),
          HodlerActionButton(
            text: l10n.cancel,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  String _failureMessage(AppLocalizations l10n, WalletConnectFailure failure) {
    switch (failure) {
      case WalletConnectFailure.notConfigured:
        return l10n.walletConnectNotConfigured;
      case WalletConnectFailure.rejected:
        return l10n.walletConnectRejected;
      case WalletConnectFailure.timeout:
        return l10n.walletConnectTimeout;
      case WalletConnectFailure.noAddress:
        return l10n.walletConnectNoAddress;
      case WalletConnectFailure.unavailable:
        return l10n.walletConnectUnavailable;
    }
  }
}
