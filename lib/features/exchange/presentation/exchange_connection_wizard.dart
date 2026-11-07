import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../domain/crypto_exchange_names.dart';

class ExchangeConnectionWizard extends StatefulWidget {
  final Function(CryptoExchangeId exchangeType, String apiKey, String? secret)
      onConnect;

  const ExchangeConnectionWizard({
    super.key,
    required this.onConnect,
  });

  @override
  State<ExchangeConnectionWizard> createState() =>
      _ExchangeConnectionWizardState();
}

class _ExchangeConnectionWizardState extends State<ExchangeConnectionWizard> {
  int _currentStep = 0;
  CryptoExchangeId? _selectedExchangeId;
  final _apiKeyController = TextEditingController();
  final _secretController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _apiKeyController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        decoration: context.glassBottomSheet,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Gaps.gap16,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _currentStep == 0 ? l10n.chooseExchange : l10n.enterApiKeys,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Gaps.gap8,
              Row(
                children: [
                  _buildStepIndicator(0, l10n.choose),
                  Expanded(child: _buildStepLine(0)),
                  _buildStepIndicator(1, l10n.configure),
                ],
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
    );
  }

  Widget _buildStepIndicator(int step, String label) {
    final isActive = _currentStep >= step;
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '${step + 1}',
              style: TextStyle(
                color: isActive
                    ? Colors.white
                    : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int step) {
    final isActive = _currentStep > step;
    return Container(
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: isActive
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15),
    );
  }

  Widget _buildExchangeSelection() {
    var l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final exchanges = ExchangeData.getAllExchanges();
    return Column(
      children: [
        Text(
          l10n.selectExchangeHint,
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemCount: exchanges.length,
          itemBuilder: (context, index) {
            final exchange = exchanges[index];
            final isSelected = _selectedExchangeId == exchange.id;
            return Semantics(
                button: true,
                selected: isSelected,
                label: exchange.name,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedExchangeId = exchange.id;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (isDark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.black.withValues(alpha: 0.06))
                          : (isDark
                              ? Colors.white.withValues(alpha: 0.04)
                              : Colors.black.withValues(alpha: 0.03)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.black.withValues(alpha: 0.08)),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            exchange.logoPath,
                            width: 56,
                            height: 56,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.tertiary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child:
                                  const Icon(Icons.account_balance, size: 32),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          exchange.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ));
          },
        ),
        const SizedBox(height: 24),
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
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(l10n.next),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildApiKeyForm() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final exchangeInfo = ExchangeData.getExchangeById(_selectedExchangeId!);
    final hintBoxColor = theme.colorScheme.onSurface.withValues(alpha: 0.06);
    final hintBorderColor = theme.colorScheme.onSurface.withValues(alpha: 0.1);
    final hintTextColor = theme.colorScheme.onSurface.withValues(alpha: 0.7);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                if (exchangeInfo != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      exchangeInfo.logoPath,
                      width: 64,
                      height: 64,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  exchangeInfo?.name ?? l10n.exchange,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: hintBoxColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: hintBorderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: hintTextColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.enterApiKeyHint,
                    style: TextStyle(
                      fontSize: 12,
                      color: hintTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.apiKey,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w500,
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
              filled: true,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.apiKeyRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          if (exchangeInfo?.requiresSecret ?? false) ...[
            Text(
              l10n.apiSecret,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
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
                filled: true,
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
            const SizedBox(height: 16),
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
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(l10n.back),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _onSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(l10n.connect),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
      );
    }
  }
}
