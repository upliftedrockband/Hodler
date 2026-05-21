import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/removable_chip.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/presentation/exchange_connection_wizard.dart';
import 'package:hodler/features/settings/presentation/pages/restore_portfolio_page.dart';
import 'package:hodler/features/transactions/presentation/empty_transactions_view.dart';
import 'package:hodler/features/transactions/presentation/transactions_view.dart';
import 'package:hodler/features/wallets/presentation/wallet_connection_form.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/loading_indicator.dart';
import '../application/transaction_bloc.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_info_dto.dart';
import '../domain/transaction_type.dart';
import 'add_transaction_form.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final notificationService = getIt<NotificationService>();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  List<TransactionInfoDto> _transactions = [];
  bool _isLoading = false;
  bool _hasActiveFilter = false;
  TransactionFilter _currentFilter = TransactionFilter.empty;

  @override
  void initState() {
    super.initState();
    _isLoading = true;
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget viewContent;
    if (_isLoading) {
      viewContent = const LoadingIndicator();
    } else if (_transactions.isEmpty && !_hasActiveFilter) {
      viewContent = NoTransactionsView(
        onConnectCryptoWallet: _navigateToConnectWallet,
        onConnectCryptoExchange: _navigateToConnectExchange,
        onRestoreFromBackup: _navigateToRestoreBackup,
      );
    } else {
      viewContent = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TransactionsView(transactions: _transactions),
          context.spacing.gapXl,
        ],
      );
    }
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        if (state is TransactionError) {
          notificationService.error(context, state.message);
        } else if (state is TransactionsLoaded) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            _hasActiveFilter = !state.filter.isEmpty;
            _currentFilter = state.filter;
          });
        } else if (state is TransactionsFiltered) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            _hasActiveFilter = state.hasActiveFilter;
            _currentFilter = state.filter;
          });
        } else if (state is TransactionAdded) {
          notificationService.success(context, l10n.transactionAdded);
          setState(() => _isLoading = false);
        } else if (state is TransactionUpdated) {
          notificationService.success(context, l10n.transactionUpdated);
          setState(() => _isLoading = false);
        } else if (state is TransactionDeleted) {
          notificationService.success(context, l10n.transactionDeleted);
          setState(() => _isLoading = false);
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        appBar: AppBar(
          title: Text(l10n.transactions),
          centerTitle: true,
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            context.read<TransactionBloc>().add(LoadTransactions());
          },
          child: Center(
            child: Container(
              alignment: AlignmentDirectional.topCenter,
              constraints: const BoxConstraints(maxWidth: 1440),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: viewContent,
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddTransactionForm()),
          ),
          child: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }

  int _getActiveFilterCount() {
    int count = 0;
    if (_currentFilter.type != null && _currentFilter.type!.isNotEmpty) {
      count += _currentFilter.type!.length;
    }
    if (_currentFilter.minFiatAmount != null) count++;
    if (_currentFilter.maxFiatAmount != null) count++;
    if (_currentFilter.minBtcAmount != null) count++;
    if (_currentFilter.maxBtcAmount != null) count++;
    if (_currentFilter.sourceType != null) count++;
    if (_currentFilter.startDate != null || _currentFilter.endDate != null)
      count++;
    return count;
  }

  Widget _buildActiveFilterChips(
      BuildContext context, TransactionFilter filter) {
    final chips = <Widget>[];
    if (filter.type != null && filter.type!.isNotEmpty) {
      for (final t in filter.type!) {
        chips.add(RemovableChip(
          label: t.label,
          onDeleted: () {
            final newSet = {...filter.type!}..remove(t);
            final updated = filter.copyWith(
              type: newSet.isEmpty ? null : newSet,
              clearType: newSet.isEmpty,
            );
            context.read<TransactionBloc>().add(FilterTransactions(updated));
          },
        ));
      }
    }
    if (filter.minFiatAmount != null) {
      chips.add(RemovableChip(
        label: 'Fiat ≥ ${filter.minFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () {
          final updated = filter.copyWith(clearMinFiatAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (filter.maxFiatAmount != null) {
      chips.add(RemovableChip(
        label: 'Fiat ≤ ${filter.maxFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () {
          final updated = filter.copyWith(clearMaxFiatAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (filter.minBtcAmount != null) {
      chips.add(RemovableChip(
        label: 'BTC ≥ ${FormattingService.bitcoinAmount(filter.minBtcAmount!)}',
        onDeleted: () {
          final updated = filter.copyWith(clearMinBtcAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (filter.maxBtcAmount != null) {
      chips.add(RemovableChip(
        label: 'BTC ≤ ${FormattingService.bitcoinAmount(filter.maxBtcAmount!)}',
        onDeleted: () {
          final updated = filter.copyWith(clearMaxBtcAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (filter.startDate != null || filter.endDate != null) {
      final df = DateFormat.Md().add_y();
      final start =
          filter.startDate != null ? df.format(filter.startDate!) : '';
      final end = filter.endDate != null ? df.format(filter.endDate!) : '';
      final label = (start.isNotEmpty && end.isNotEmpty)
          ? 'Date: $start - $end'
          : start.isNotEmpty
              ? 'Date: since $start'
              : 'Date: until $end';
      chips.add(RemovableChip(
        label: label,
        onDeleted: () {
          final updated = filter.copyWith(
            clearStartDate: true,
            clearEndDate: true,
          );
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (filter.sourceType != null) {
      chips.add(RemovableChip(
        label: 'Source: ${filter.sourceType!.name}',
        onDeleted: () {
          final updated = filter.copyWith(clearSourceType: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  String _calculateNetFiatSpent() {
    double balance = 0.0;
    if (_transactions.isEmpty) return '-';
    for (var t in _transactions) {
      if (t.type.isReceiveOrBuy)
        balance += t.fiatAmount.amount;
      else if (t.type.isSendOrSell) balance -= t.fiatAmount.amount;
    }
    final currency = _transactions.first.fiatAmount.fiatCurrency;
    return FiatAmountDto(amount: balance, fiatCurrency: currency).toString();
  }

  void _navigateToConnectWallet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ConnectWalletForm(),
      ),
    );
  }

  void _navigateToConnectExchange() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => ExchangeConnectionWizard(
        onConnect: (exchangeType, apiKey, secret) {
          context.read<ExchangeBloc>().add(
                ConnectExchange(
                    cryptoExchangeId: exchangeType,
                    apiKey: apiKey,
                    secret: secret),
              );
          Navigator.pop(context);
          context.read<TransactionBloc>().add(LoadTransactions());
        },
      ),
    );
  }

  void _navigateToRestoreBackup() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RestorePortfolioPage()),
    );
  }
}
