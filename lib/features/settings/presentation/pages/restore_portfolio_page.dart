import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/responsive_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../application/settings_bloc.dart';
import '../../application/settings_event.dart';
import '../../application/settings_state.dart';
import '../../domain/settings_error_mapper.dart';

class RestorePortfolioPage extends StatefulWidget {
  const RestorePortfolioPage({super.key});

  @override
  State<RestorePortfolioPage> createState() => _RestorePortfolioPageState();
}

class _RestorePortfolioPageState extends State<RestorePortfolioPage> {
  final _encryptionKeyController = TextEditingController();
  Uint8List? _selectedFileBytes;
  String? _selectedFileName;

  @override
  void dispose() {
    _encryptionKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notificationService = getIt<NotificationService>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.restorePortfolio)),
      body: BlocListener<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is PortfolioRestoreCompleted) {
            notificationService.success(context, l10n.portfolioRestoreSuccess);
            Navigator.pop(context);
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
                _buildFilePickerSection(context),
                if (_selectedFileBytes != null) ...[
                  Gaps.gap24,
                  _buildEncryptionKeyField(context),
                ],
                Gaps.gap24,
                _buildRestoreButton(context),
              ],
            ),
          ),
        ),
      ),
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
              l10n.restorePortfolioInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilePickerSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.selectBackupFile,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        Gaps.gap8,
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _pickFile,
            icon: Icon(
              Icons.folder_open,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: Text(
              _selectedFileName ?? l10n.selectBackupFile,
              style: TextStyle(
                color: _selectedFileName != null
                    ? Theme.of(context).colorScheme.onSurface
                    : null,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: context.insets.vMd,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.radii.sm),
              ),
            ),
          ),
        ),
      ],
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

  Widget _buildRestoreButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isLoading = state is SettingsLoading;
        final canRestore = _selectedFileBytes != null;
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (isLoading || !canRestore) ? null : _restore,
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
                    l10n.restorePortfolio,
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

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: AppLocalizations.of(context)!.selectBackupFile,
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _selectedFileBytes = result.files.single.bytes;
        _selectedFileName = result.files.single.name;
      });
    }
  }

  void _restore() {
    if (_selectedFileBytes == null) return;
    final encryptionKey = _encryptionKeyController.text;
    context.read<SettingsBloc>().add(
          RestorePortfolio(
            fileBytes: _selectedFileBytes!,
            encryptionKey: encryptionKey.isEmpty ? null : encryptionKey,
          ),
        );
  }
}
