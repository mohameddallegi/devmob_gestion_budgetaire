import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';

import '../../models/tx_type.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_bar.dart';
import 'add_transaction_page.dart';

class TransactionDetailPage extends StatelessWidget {
  const TransactionDetailPage({super.key, required this.transactionId});

  final int transactionId;

  @override
  Widget build(BuildContext context) {
    final tx = context.watch<TransactionProvider>().byId(transactionId);
    final budget = context.watch<BudgetProvider>();

    if (tx == null) {
      return Scaffold(
        appBar: buildAppBar('Transaction Details'),
        body: const Center(child: Text('This transaction no longer exists.')),
      );
    }

    final isIncome = tx.type == TxType.income;
    final category = budget.categoryById(tx.categoryId);

    return Scaffold(
      appBar: buildAppBar('Transaction Details'),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 8),
          Center(
            child: Text(
              formatSigned(tx.amount, tx.type),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: isIncome ? AppColors.income : AppColors.expense,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              tx.type.label,
              style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 28),
          _Row(label: 'Category', value: category?.name ?? 'Uncategorized'),
          _Row(label: 'Date', value: formatDate(tx.date)),
          _Row(label: 'Description', value: tx.description.isEmpty ? '—' : tx.description),
          _Row(label: 'Payment', value: tx.payment),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AddTransactionPage(editing: tx)),
                  ),
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dangerBg,
                    foregroundColor: AppColors.danger,
                  ),
                  onPressed: () => _confirmDelete(context),
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final provider = context.read<TransactionProvider>();
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      navigator.pop();
      await provider.delete(transactionId);
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
