import 'package:flutter/material.dart' hide Category;
import 'package:provider/provider.dart';

import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/budget_service.dart';
import '../../theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/month_selector.dart';
import 'add_budget_goal_page.dart';

class BudgetGoalPage extends StatefulWidget {
  const BudgetGoalPage({super.key});

  @override
  State<BudgetGoalPage> createState() => _BudgetGoalPageState();
}

class _BudgetGoalPageState extends State<BudgetGoalPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _openForm({GoalProgress? editing}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddBudgetGoalPage(month: _month, editing: editing?.goal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budget = context.watch<BudgetProvider>();
    final transactions = context.watch<TransactionProvider>().transactions;
    final goals = budget.progressForMonth(transactions, _month);

    return Scaffold(
      appBar: buildAppBar('Budget Goals'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: MonthSelector(
              month: _month,
              onChanged: (m) => setState(() => _month = m),
            ),
          ),
          Expanded(
            child: goals.isEmpty
                ? const EmptyState(
                    icon: Icons.flag_outlined,
                    message:
                        'No goals for this month.\nSet a limit, for example 150 DT for Food.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    itemCount: goals.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _GoalCard(
                      progress: goals[i],
                      name: budget.categoryById(goals[i].goal.categoryId)?.name ??
                          'Category',
                      onTap: () => _openForm(editing: goals[i]),
                      onDelete: () => _confirmDelete(goals[i]),
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: ElevatedButton(
                onPressed: () => _openForm(),
                child: const Text('+ Add Budget Goal'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(GoalProgress progress) async {
    final budget = context.read<BudgetProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this goal?'),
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
    if (confirmed == true) await budget.deleteGoal(progress.goal);
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.progress,
    required this.name,
    required this.onTap,
    required this.onDelete,
  });

  final GoalProgress progress;
  final String name;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  Color get _color {
    switch (progress.state) {
      case GoalState.onTrack:
        return AppColors.primary;
      case GoalState.warning:
        return AppColors.warning;
      case GoalState.exceeded:
        return AppColors.danger;
    }
  }

  String get _message {
    switch (progress.state) {
      case GoalState.onTrack:
        return '${formatMoney(progress.remaining)} left';
      case GoalState.warning:
        return 'Almost at the limit: ${formatMoney(progress.remaining)} left';
      case GoalState.exceeded:
        return 'Over the limit by ${formatMoney(-progress.remaining)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  Text(
                    '${progress.spent.toStringAsFixed(0)} / ${progress.goal.limit.toStringAsFixed(0)} DT',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                  IconButton(
                    tooltip: 'Delete goal',
                    icon: const Icon(Icons.delete_outline, size: 20),
                    color: AppColors.textMuted,
                    onPressed: onDelete,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress.ratio.clamp(0.0, 1.0),
                    minHeight: 10,
                    color: _color,
                    backgroundColor: const Color(0xFFDDE5F1),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(_message, style: TextStyle(fontSize: 13, color: _color)),
            ],
          ),
        ),
      ),
    );
  }
}
