import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/tx_type.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../theme.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/transaction_tile.dart';
import 'transaction_detail_page.dart';

class TransactionListPage extends StatefulWidget {
  const TransactionListPage({super.key});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  String _query = '';
  TxType? _filter;

  @override
  Widget build(BuildContext context) {
    final all = context.watch<TransactionProvider>().transactions;
    final budget = context.watch<BudgetProvider>();
    final query = _query.trim().toLowerCase();

    final shown = all.where((t) {
      if (_filter != null && t.type != _filter) return false;
      if (query.isEmpty) return true;
      final category = budget.categoryById(t.categoryId)?.name ?? '';
      return '${t.description} $category'.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: buildAppBar('Transactions'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: inputDecoration(
                'Search transactions',
                suffixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _chip('All', null),
                const SizedBox(width: 8),
                _chip('Income', TxType.income),
                const SizedBox(width: 8),
                _chip('Expenses', TxType.expense),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: shown.isEmpty
                ? EmptyState(
                    icon: Icons.receipt_long_outlined,
                    message: all.isEmpty
                        ? 'No transactions yet. Tap + to add your first one.'
                        : 'No transactions match your search.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                    itemCount: shown.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final t = shown[i];
                      return TransactionTile(
                        transaction: t,
                        category: budget.categoryById(t.categoryId),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TransactionDetailPage(transactionId: t.id!),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, TxType? type) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == type,
      onSelected: (_) => setState(() => _filter = type),
    );
  }
}
