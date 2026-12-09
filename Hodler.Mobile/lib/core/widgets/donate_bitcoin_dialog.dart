import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/services/public_bitcoin_price_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/bottom_sheet_header.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:qr_flutter/qr_flutter.dart';

/// How the donation form reaches the visitor. A phone gets a sheet, the way
/// every other task in the app arrives; a wide window keeps the centred dialog
/// that puts the code and the hand-off side by side.
enum DonateBitcoinPresentation { dialog, sheet }

/// Opens the on-chain donation form. The button that leads here is a support
/// route, not a payment integration: Hodler never touches the funds, it only
/// shows the project's address and hands a `bitcoin:` link to the user's own
/// wallet.
///
/// A compact window gets a modal bottom sheet: the form is long, and a sheet
/// rises from the thumb's end, dismisses with the drag the user already knows
/// and never floats a phone-sized card in a page of dead margin.
///
/// [currency] denominates the preset amounts. Pass [bitcoinPrice] when the app
/// already knows the live price in that currency (the dashboard summary); when
/// it is omitted the dialog asks the instance's anonymous market route, which
/// is what the signed-out landing page relies on.
Future<void> showDonateBitcoinDialog(
  BuildContext context, {
  FiatCurrency currency = FiatCurrency.usDollar,
  double? bitcoinPrice,
}) async {
  if (MediaQueryService.isCompact(context)) {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => DonateBitcoinDialog(
        currency: currency,
        bitcoinPrice: bitcoinPrice,
        presentation: DonateBitcoinPresentation.sheet,
      ),
    );
    return;
  }

  await showDialog<void>(
    context: context,
    builder: (_) =>
        DonateBitcoinDialog(currency: currency, bitcoinPrice: bitcoinPrice),
  );
}

/// The bitcoin.org-style donation form: QR code, an "Open in wallet" hand-off,
/// the address with a copy action, and an optional amount that prefills the
/// wallet request.
class DonateBitcoinDialog extends StatefulWidget {
  const DonateBitcoinDialog({
    super.key,
    this.currency = FiatCurrency.usDollar,
    this.bitcoinPrice,
    this.presentation = DonateBitcoinPresentation.dialog,
  });

  static const String address = AppLinks.bitcoinDonationAddress;

  /// The fiat amounts offered as quick presets, denominated in [currency].
  static const List<int> presetFiat = [10, 25, 50];

  /// The display currency of the preset tiles. [FiatCurrency.none] (an instance
  /// that has not reported a currency yet) falls back to US dollars.
  final FiatCurrency currency;

  /// Price of one bitcoin in [currency], when the caller already has it.
  final double? bitcoinPrice;

  /// The route that is showing this form. The sheet supplies its own chrome
  /// (drag handle, glass surface, safe area), so the dialog's card, tinted
  /// header block and 20px page gutters are skipped there in favour of the
  /// sheet's 16px ones.
  final DonateBitcoinPresentation presentation;

  /// A `bitcoin:` payment request for the project address. Wallets ignore an
  /// empty or zero amount, so the parameter is omitted rather than sent as
  /// `0`.
  static String walletUri({double? btcAmount}) {
    final amount = _formatAmount(btcAmount);
    return amount == null
        ? 'bitcoin:$address'
        : 'bitcoin:$address?amount=$amount';
  }

  /// The bitcoin `fiat` buys at [price] (one coin in the same currency), or
  /// null while the price is unknown. Rounded to a whole satoshi, because the
  /// presets must never ask for a fraction the wallet cannot send.
  static double? fiatToBitcoin(num fiat, double? price) {
    if (price == null || price <= 0) return null;
    final btc = fiat / price;
    if (btc <= 0) return null;
    return double.parse(btc.toStringAsFixed(8));
  }

  /// Fixed-point BTC notation without trailing zeros, which is what the
  /// payment URI expects (`0.0001`, not `0.00010000`).
  static String? _formatAmount(double? btc) {
    if (btc == null || btc <= 0) return null;
    return btc.toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  State<DonateBitcoinDialog> createState() => _DonateBitcoinDialogState();
}

class _DonateBitcoinDialogState extends State<DonateBitcoinDialog> {
  final _amountController = TextEditingController();
  int? _selectedFiat;
  double? _bitcoinPrice;

  @override
  void initState() {
    super.initState();
    _bitcoinPrice = widget.bitcoinPrice;
    if (_bitcoinPrice == null) _loadBitcoinPrice();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  FiatCurrency get _currency => widget.currency == FiatCurrency.none
      ? FiatCurrency.usDollar
      : widget.currency;

  String get _currencySymbol =>
      _currency.symbol.isEmpty ? _currency.code : _currency.symbol;

  /// The signed-out landing has no summary, so it asks the instance. A failed
  /// lookup simply leaves the preset tiles out; the wallet hand-off and the
  /// manual amount keep working.
  Future<void> _loadBitcoinPrice() async {
    final price = await loadPublicBitcoinPrice(_currency);
    if (!mounted || price == null) return;
    setState(() => _bitcoinPrice = price);
  }

  /// What one fiat preset buys at the current price, or null while the price
  /// is unknown.
  double? _btcForPreset(int fiat) =>
      DonateBitcoinDialog.fiatToBitcoin(fiat, _bitcoinPrice);

  String _fiatLabel(int fiat) => NumberFormat.currency(
    symbol: _currencySymbol,
    decimalDigits: 0,
  ).format(fiat);

  String get _shortAddress =>
      FormattingService.shorten(DonateBitcoinDialog.address, start: 12, end: 8);

  double? get _btcAmount {
    final parsed = double.tryParse(
      _amountController.text.trim().replaceAll(',', '.'),
    );
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  String get _walletUri => DonateBitcoinDialog.walletUri(btcAmount: _btcAmount);

  void _selectPreset(int fiat, double btc) {
    final text = btc.toStringAsFixed(8);
    setState(() {
      _selectedFiat = fiat;
      _amountController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  /// The typed text is the source of truth, so a preset stops looking selected
  /// as soon as the field changes (the URI follows the field either way).
  void _onAmountChanged(String _) => setState(() => _selectedFiat = null);

  Future<void> _copyAddress() async {
    await FormattingService.copyToClipboard(DonateBitcoinDialog.address);
    if (!mounted) return;
    NotificationService().showSnackBar(
      context,
      AppLocalizations.of(context)!.copiedToClipboard,
    );
  }

  Future<void> _openInWallet() async {
    await openExternalUri(context, Uri.parse(_walletUri));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    final presets = [
      for (final fiat in DonateBitcoinDialog.presetFiat)
        (fiat: fiat, btc: _btcForPreset(fiat)),
    ];

    final details = _buildDetails(
      context,
      l10n: l10n,
      theme: theme,
      presets: presets,
      // The sheet has the full phone width to fill, so the code grows into it:
      // scanning is the reason this surface exists. The dialog keeps the
      // reference size, where the hand-off sits beside the code.
      maxQrSize: widget.presentation == DonateBitcoinPresentation.sheet
          ? 232
          : 180,
    );

    if (widget.presentation == DonateBitcoinPresentation.sheet) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Container(
            decoration: context.glassBottomSheet,
            child: SafeArea(
              top: false,
              child: Padding(
                // Keep the amount field above the keyboard while it is open.
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              BottomSheetHeader(
                                title: l10n.donateTitle,
                                closeTooltip: l10n.close,
                              ),
                              const SizedBox(height: 2),
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 8,
                                ),
                                child: Text(
                                  l10n.donateBitcoinIntro,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                          child: details,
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

    return Dialog(
      backgroundColor: cs.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 680, maxHeight: maxHeight),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _Header(title: l10n.donateTitle, body: l10n.donateBitcoinIntro),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: details,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(
    BuildContext context, {
    required AppLocalizations l10n,
    required ThemeData theme,
    required List<({int fiat, double? btc})> presets,
    required double maxQrSize,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _PaymentCard(
          uri: _walletUri,
          address: _shortAddress,
          maxQrSize: maxQrSize,
          onCopyAddress: _copyAddress,
          onOpenWallet: _openInWallet,
        ),
        SizedBox(height: context.spacing.xl),
        Text(
          l10n.donateBitcoinPrefillAmount,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        if (presets.any((preset) => preset.btc != null)) ...[
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final tiles = [
                for (final preset in presets)
                  _PresetTile(
                    label: _fiatLabel(preset.fiat),
                    btc: preset.btc!,
                    selected: _selectedFiat == preset.fiat,
                    onTap: () => _selectPreset(preset.fiat, preset.btc!),
                  ),
              ];
              // Each tile carries the fiat amount and the BTC it
              // buys; below this width both lines no longer fit,
              // so the tiles take the full width one under the
              // other instead of truncating the amount.
              if (constraints.maxWidth < 420) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < tiles.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      tiles[i],
                    ],
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < tiles.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(child: tiles[i]),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
        const SizedBox(height: 18),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            TextInputFormatter.withFunction((oldValue, newValue) {
              if (!RegExp(r'^\d*[.,]?\d{0,8}$').hasMatch(newValue.text)) {
                return oldValue;
              }
              return newValue;
            }),
          ],
          onChanged: _onAmountChanged,
          decoration: InputDecoration(
            labelText: l10n.donateBitcoinBtcAmount,
            hintText: '0.00000000',
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: AppThemes.raised(context, 0.035),
      padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: AppLocalizations.of(context)!.close,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The gray inner plate: QR on the left (top on narrow screens), the wallet
/// hand-off and the address on the right.
class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.uri,
    required this.address,
    required this.maxQrSize,
    required this.onCopyAddress,
    required this.onOpenWallet,
  });

  final String uri;
  final String address;
  final VoidCallback onCopyAddress;
  final VoidCallback onOpenWallet;

  /// The largest the code grows on a narrow card. The sheet has the phone's
  /// own width to fill; the dialog keeps it small enough that the hand-off
  /// beside it stays in view.
  final double maxQrSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppThemes.raised(context, 0.045),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppThemes.hairline(context)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 500;
          // A phone does not have the width for the reference form's two
          // columns, so the code takes the space it is given (232px on a
          // 390px phone is ~5px per module for a `bitcoin:` request) instead
          // of floating at a size that asks the user to lean in.
          final qrSize = wide
              ? 216.0
              : (constraints.maxWidth < maxQrSize
                    ? constraints.maxWidth
                    : maxQrSize);
          final qr = _QrPlate(uri: uri, size: qrSize);
          final details = _PaymentDetails(
            address: address,
            onCopyAddress: onCopyAddress,
            onOpenWallet: onOpenWallet,
          );
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                qr,
                const SizedBox(width: 22),
                Expanded(child: details),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: qr),
              const SizedBox(height: 20),
              details,
            ],
          );
        },
      ),
    );
  }
}

class _PaymentDetails extends StatelessWidget {
  const _PaymentDetails({
    required this.address,
    required this.onCopyAddress,
    required this.onOpenWallet,
  });

  final String address;
  final VoidCallback onCopyAddress;
  final VoidCallback onOpenWallet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    // Letter-spacing is a Latin display device; it breaks the joins of Arabic
    // and Persian script, so the two RTL locales keep their natural tracking.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.donateBitcoinSendWith,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.donateBitcoinOnly,
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: rtl ? 0 : 1.2,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: onOpenWallet,
            style: FilledButton.styleFrom(
              backgroundColor: AppThemes.primary,
              foregroundColor: AppThemes.onAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontFamily: AppThemes.fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(l10n.donateBitcoinOpenInWallet),
          ),
        ),
        const SizedBox(height: 16),
        Divider(color: AppThemes.hairline(context), height: 1),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cs.outline),
          ),
          child: Row(
            children: [
              Expanded(
                child: Tooltip(
                  message: DonateBitcoinDialog.address,
                  child: Text(
                    address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppThemes.mono(13, cs.onSurface),
                  ),
                ),
              ),
              IconButton(
                onPressed: onCopyAddress,
                tooltip: l10n.donateBitcoinCopyAddress,
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.copy_rounded, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QrPlate extends StatelessWidget {
  const _QrPlate({required this.uri, required this.size});

  final String uri;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemes.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppThemes.hairline(context)),
      ),
      child: QrImageView(
        data: uri,
        padding: EdgeInsets.zero,
        backgroundColor: AppThemes.surfaceLight,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: AppThemes.textLight,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: AppThemes.textLight,
        ),
        semanticsLabel: l10n.donateBitcoinQrLabel,
        errorStateBuilder: (_, _) =>
            const Icon(Icons.qr_code, size: 48, color: AppThemes.textLight),
      ),
    );
  }
}

/// One fiat amount: the value the user recognizes, and the bitcoin it buys at
/// today's price.
class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.label,
    required this.btc,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double btc;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppThemes.primary.withValues(alpha: 0.10)
              : cs.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppThemes.primary : cs.outline,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.donateBitcoinPresetBtc(btc.toStringAsFixed(8)),
              textAlign: TextAlign.center,
              maxLines: 1,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
