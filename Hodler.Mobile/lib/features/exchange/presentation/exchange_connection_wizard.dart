import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/bottom_sheet_header.dart';
import 'package:hodler/core/widgets/connect_wizard_steps.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';
import 'package:hodler/features/exchange/presentation/exchange_logo.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../domain/crypto_exchange_names.dart';

class ExchangeConnectionWizard extends StatefulWidget {
  final Function(
    CryptoExchangeId exchangeType,
    String apiKey,
    String? secret,
    String? passphrase,
  )
  onConnect;

  const ExchangeConnectionWizard({super.key, required this.onConnect});

  @override
  State<ExchangeConnectionWizard> createState() =>
      _ExchangeConnectionWizardState();
}

class _ExchangeConnectionWizardState extends State<ExchangeConnectionWizard> {
  int _currentStep = 0;
  CryptoExchangeId? _selectedExchangeId;
  final _apiKeyController = TextEditingController();
  final _secretController = TextEditingController();
  final _passphraseController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _apiKeyController.dispose();
    _secretController.dispose();
    _passphraseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Container(
          decoration: context.glassBottomSheet,
          child: SafeArea(
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                // A bottom sheet spans the window on desktop; the wizard keeps
                // one readable column (header, steps, grid, action) instead of
                // stretching its tiles and text fields across the page.
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BottomSheetHeader(
                        title: _currentStep == 0
                            ? l10n.chooseExchange
                            : l10n.enterApiKeys,
                        closeTooltip: l10n.close,
                      ),
                      Gaps.gap8,
                      ConnectWizardSteps(
                        currentStep: _currentStep,
                        labels: [l10n.choose, l10n.configure],
                      ),
                      Gaps.gap24,
                      Flexible(
                        child: SingleChildScrollView(
                          child: _currentStep == 0
                              ? _buildExchangeSelection()
                              : _buildApiKeyForm(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExchangeSelection() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final exchanges = ExchangeData.selectable;

    // Four marks fit across a phone sheet, so the whole catalogue is glanceable
    // in a few short rows instead of six tall ones.
    final columns = exchanges.length >= 4 ? 4 : 2;
    final foreground = theme.colorScheme.onSurface;
    final radius = BorderRadius.circular(context.radii.md);

    return Column(
      children: [
        Text(
          l10n.selectExchangeHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        Gaps.gap24,
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 92,
          ),
          itemCount: exchanges.length,
          itemBuilder: (context, index) {
            final exchange = exchanges[index];
            final isSelected = _selectedExchangeId == exchange.id;
            return Semantics(
              button: true,
              selected: isSelected,
              label: exchange.name,
              excludeSemantics: true,
              child: Material(
                color: isSelected
                    ? theme.colorScheme.primary.withValues(alpha: 0.1)
                    : foreground.withValues(alpha: isDark ? 0.04 : 0.025),
                borderRadius: radius,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedExchangeId = exchange.id;
                    });
                  },
                  borderRadius: radius,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : foreground.withValues(alpha: isDark ? 0.08 : 0.1),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ExchangeLogo(
                                logoPath: exchange.logoPath,
                                name: exchange.name,
                                size: 42,
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                width: double.infinity,
                                child: Text(
                                  exchange.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: foreground,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          PositionedDirectional(
                            top: 0,
                            end: 0,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check,
                                size: 12,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        Gaps.gap24,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _selectedExchangeId != null
                ? () {
                    setState(() {
                      _currentStep = 1;
                    });
                  }
                : null,
            child: Text(l10n.next),
          ),
        ),
      ],
    );
  }

  Widget _buildApiKeyForm() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final exchangeInfo = ExchangeData.getExchangeById(_selectedExchangeId!);
    final hintBackground = theme.colorScheme.onSurface.withValues(
      alpha: isDark ? 0.06 : 0.03,
    );
    final hintTextColor = theme.colorScheme.onSurfaceVariant;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (exchangeInfo != null) ...[
            Center(
              child: Column(
                children: [
                  ExchangeLogo(
                    logoPath: exchangeInfo.logoPath,
                    name: exchangeInfo.name,
                    size: 56,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    exchangeInfo.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Gaps.gap24,
          ],
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: hintBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.colorScheme.outline),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: hintTextColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.enterApiKeyHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: hintTextColor,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Gaps.gap16,
          Text(
            l10n.apiKey,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _apiKeyController,
            decoration: InputDecoration(
              hintText: l10n.enterApiKey,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.apiKeyRequired;
              }
              return null;
            },
          ),
          Gaps.gap16,
          if (exchangeInfo?.requiresSecret ?? false) ...[
            Text(
              l10n.apiSecret,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _secretController,
              decoration: InputDecoration(
                hintText: l10n.enterApiSecret,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              obscureText: true,
              validator: (value) {
                if (exchangeInfo?.requiresSecret ?? false) {
                  if (value == null || value.isEmpty) {
                    return l10n.apiSecretRequired;
                  }
                }
                return null;
              },
            ),
            Gaps.gap16,
          ],
          if (exchangeInfo?.requiresPassphrase ?? false) ...[
            Text(
              l10n.passphrase,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _passphraseController,
              decoration: InputDecoration(
                hintText: l10n.enterPassphrase,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              obscureText: true,
              validator: (value) {
                if (exchangeInfo?.requiresPassphrase ?? false) {
                  if (value == null || value.isEmpty) {
                    return l10n.passphraseRequired;
                  }
                }
                return null;
              },
            ),
            Gaps.gap16,
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _currentStep = 0;
                      _apiKeyController.clear();
                      _secretController.clear();
                      _passphraseController.clear();
                    });
                  },
                  child: Text(l10n.back),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _onSubmit,
                  child: Text(l10n.connect),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onConnect(
        _selectedExchangeId!,
        _apiKeyController.text,
        _secretController.text.isNotEmpty ? _secretController.text : null,
        _passphraseController.text.isNotEmpty
            ? _passphraseController.text
            : null,
      );
    }
  }
}
