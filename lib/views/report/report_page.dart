import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/tx_type.dart';
import '../../providers/budget_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/budget_service.dart';
import '../../services/chart_service.dart';
import '../../theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/month_selector.dart';
import 'chart_view.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  TxType _type = TxType.expense;

  @override
  Widget build(BuildContext context) {
    final all = context.watch<TransactionProvider>().transactions;
    final categories = context.watch<BudgetProvider>().categories;

    final inMonth = BudgetService.forMonth(all, _month);
    final income = BudgetService.totalIncome(inMonth);
    final expense = BudgetService.totalExpense(inMonth);
    final slices = ChartService.categorySlices(inMonth, categories, _type);
    final balances = ChartService.monthlyBalances(all, end: _month);

    return Scaffold(
      appBar: buildAppBar('Reports & Statistics'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          MonthSelector(
            month: _month,
            onChanged: (m) => setState(() => _month = m),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(child: _Total(label: 'Income', value: income)),
                Expanded(child: _Total(label: 'Expenses', value: expense)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<TxType>(
            segments: const [
              ButtonSegment(value: TxType.expense, label: Text('Expenses')),
              ButtonSegment(value: TxType.income, label: Text('Income')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),
          ChartView(slices: slices, balances: balances, type: _type),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
        const SizedBox(height: 4),
        Text(
          formatMoney(value),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}
