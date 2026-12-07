import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/file_downloader.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../application/settings_bloc.dart';
import '../../application/settings_event.dart';
import '../../application/settings_state.dart';
import '../../domain/settings_error_mapper.dart';

class BackupPortfolioPage extends StatefulWidget {
  const BackupPortfolioPage({super.key});

  @override
  State<BackupPortfolioPage> createState() => _BackupPortfolioPageState();
}

class _BackupPortfolioPageState extends State<BackupPortfolioPage> {
  final _encryptionKeyController = TextEditingController();
  String _selectedFormat = 'json';

  @override
  void dispose() {
    _encryptionKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notificationService = getIt<NotificationService>();
    final isJson = _selectedFormat == 'json';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupPortfolio)),
      body: BlocListener<SettingsBloc, SettingsState>(
        listener: (context, state) async {
          if (state is PortfolioBackupCompleted) {
            await _handleBackupCompleted(
                context, state.bytes, l10n, notificationService);
          } else if (state is SettingsError) {
            notificationService.error(
              context,
              localizedSettingsError(context, state.message),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsivePageBody(
            maxWidth: 700,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoSection(context),
                Gaps.gap24,
                _buildFormatSelector(context),
                if (isJson) ...[
                  Gaps.gap24,
                  _buildEncryptionKeyField(context),
                ],
                Gaps.gap24,
                _buildBackupButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormatSelector(BuildContext context) {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'json', label: Text('JSON')),
        ButtonSegment(value: 'csv', label: Text('CSV')),
      ],
      selected: {_selectedFormat},
      onSelectionChanged: (selected) {
        setState(() => _selectedFormat = selected.first);
      },
    );
  }

  Widget _buildInfoSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: context.insets.md,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withAlpha(25),
        borderRadius: BorderRadius.circular(context.radii.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: Theme.of(context).colorScheme.primary,
            size: UiConstants.iconSizeMd,
          ),
          Gaps.gapW12,
          Expanded(
            child: Text(
              l10n.backupPortfolioInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEncryptionKeyField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.encryptionKey,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        Gaps.gap8,
        TextField(
          controller: _encryptionKeyController,
          obscureText: true,
          decoration: InputDecoration(
            hintText: l10n.encryptionKeyHint,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radii.sm),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackupButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isLoading = state is SettingsLoading;
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : _backup,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: context.insets.vMd,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.radii.md),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    l10n.backupPortfolio,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Future<void> _handleBackupCompleted(
    BuildContext context,
    Uint8List bytes,
    AppLocalizations l10n,
    NotificationService notificationService,
  ) async {
    final timestamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
    final ext = _selectedFormat == 'csv' ? 'csv' : 'json';
    final fileName = 'portfolio-backup-$timestamp.$ext';

    try {
      downloadFile(bytes, fileName);
      if (context.mounted) {
        notificationService.success(context, l10n.portfolioBackupSuccess);
        Navigator.pop(context);
      }
    } catch (_) {
      try {
        final outputFile = await FilePicker.platform.saveFile(
          dialogTitle: l10n.backupPortfolio,
          fileName: fileName,
          bytes: bytes,
        );
        if (outputFile != null && context.mounted) {
          notificationService.success(context, l10n.portfolioBackupSuccess);
          Navigator.pop(context);
        }
      } catch (_) {
        if (context.mounted) {
          notificationService.error(context, l10n.portfolioBackupError);
        }
      }
    }
  }

  Future<void> _backup() async {
    final encryptionKey = _encryptionKeyController.text.trim();
    final hasKey = encryptionKey.isNotEmpty;

    if (!hasKey) {
      final l10n = AppLocalizations.of(context)!;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.backupWithoutEncryptionTitle),
          content: Text(l10n.backupWithoutEncryptionBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.backupWithoutEncryptionConfirm),
            ),
          ],
        ),
      );

      if (confirmed != true || !mounted) return;
    }

    context.read<SettingsBloc>().add(
          BackupPortfolio(
            encryptionKey: hasKey ? encryptionKey : null,
            format: _selectedFormat,
            acknowledgePlaintext: !hasKey,
          ),
        );
  }
}
