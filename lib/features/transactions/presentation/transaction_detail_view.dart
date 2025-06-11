import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../domain/blockchain_transaction_dto.dart';
import '../domain/transaction_type.dart';

class TransactionDetailView extends StatelessWidget {
  final BlockchainTransactionDto transaction;
  final String walletAddress;

  const TransactionDetailView({
    super.key,
    required this.transaction,
    required this.walletAddress,
  });

  @override
  Widget build(BuildContext context) {
    final isReceive = transaction.transactionType == TransactionType.received;
    final amountColor = isReceive ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(
        title: Text('Transaction Details'),
        actions: [
          IconButton(
            icon: Icon(Icons.copy),
            onPressed: () => _copyToClipboard(context, walletAddress),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Address header
            _buildAddressHeader(context),
            const SizedBox(height: 16),

            // Value and status row
            _buildValueStatusRow(amountColor),
            const SizedBox(height: 24),

            // Tabs
            _buildDetailTabs(context),
            const SizedBox(height: 16),

            // Transaction details
            _buildTransactionDetails(amountColor, context),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _shortenAddress(walletAddress),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          'Updated ${DateFormat('d MMM, y').format(DateTime.now())} at ${DateFormat('HH:mm').format(DateTime.now())}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildValueStatusRow(Color amountColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              transaction.fiatValue.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: amountColor,
              ),
            ),
            Text(
              '${transaction.amount} ₿',
              style: TextStyle(color: amountColor),
            ),
          ],
        ),
        Chip(
          label: Text(transaction.status.name),
          backgroundColor:
              transaction.status == BlockchainTransactionStatus.confirmed
                  ? Colors.green.withOpacity(0.2)
                  : Colors.orange.withOpacity(0.2),
        ),
      ],
    );
  }

  Widget _buildDetailTabs(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Transactions'),
              Tab(text: 'Earn'),
            ],
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
          ),
          SizedBox(
            height: 300, // Adjust based on content
            child: TabBarView(
              children: [
                _buildOverviewTab(context),
                Center(child: Text('Transactions content')),
                Center(child: Text('Earn content')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      children: [
        ListTile(
          title: Text('Transaction Type'),
          subtitle: Text(transaction.transactionType.label),
        ),
        ListTile(
          title: Text('Amount'),
          subtitle: Text(
              '${transaction.amount} ₿ (${transaction.fiatValue.toString()})'),
        ),
        ListTile(
          title: Text('Date'),
          subtitle:
              Text(DateFormat.yMMMd().add_jm().format(transaction.timestamp)),
        ),
        ListTile(
          title: Text('Network'),
          subtitle: Text('Bitcoin'),
        ),
        ListTile(
          title: Text('Status'),
          subtitle: Text(transaction.status.label),
        ),
        ListTile(
          title: Text('Transaction Hash'),
          subtitle: Row(
            children: [
              Text(_shortenHash(transaction.transactionHash)),
              IconButton(
                icon: Icon(Icons.copy, size: 16),
                onPressed: () =>
                    _copyToClipboard(context, transaction.transactionHash),
              ),
            ],
          ),
        ),
        ListTile(
          title: Text('Network Fee'),
          subtitle: Text(
              '${transaction.networkFee} ₿ (${transaction.fiatFee.toString()})'),
        ),
      ],
    );
  }

  Widget _buildTransactionDetails(Color amountColor, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transaction Details',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildDetailRow(context, 'From', transaction.fromAddress),
                const Divider(),
                _buildDetailRow(context, 'To', transaction.toAddress),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              _shortenAddress(value),
              softWrap: true,
            ),
          ),
          IconButton(
            icon: Icon(Icons.copy, size: 16),
            onPressed: () => _copyToClipboard(context, value),
          ),
        ],
      ),
    );
  }

  String _shortenAddress(String address) {
    if (address.length <= 10) return address;
    return '${address.substring(0, 6)}...${address.substring(address.length - 4)}';
  }

  String _shortenHash(String hash) {
    if (hash.length <= 10) return hash;
    return '${hash.substring(0, 6)}...${hash.substring(hash.length - 4)}';
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied to clipboard')),
    );
  }
}
