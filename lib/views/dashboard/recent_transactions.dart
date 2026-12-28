import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/transaction_tile.dart';
import '../transaction/transaction_detail_page.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<TransactionProvider>().recent();
    final budget = context.watch<BudgetProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent transactions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            TextButton(onPressed: onSeeAll, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 8),
        if (recent.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            message: 'No transactions yet. Tap + to add your first one.',
          )
        else
          for (final t in recent)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TransactionTile(
                transaction: t,
                category: budget.categoryById(t.categoryId),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TransactionDetailPage(transactionId: t.id!),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
