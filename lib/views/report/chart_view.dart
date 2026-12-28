import 'package:flutter/material.dart' hide Category;

import '../../models/tx_type.dart';
import '../../services/chart_service.dart';
import '../../theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/bar_chart_widget.dart';
import '../../widgets/pie_chart_widget.dart';

/// Pie chart, category table and monthly balance chart.
class ChartView extends StatelessWidget {
  const ChartView({
    super.key,
    required this.slices,
    required this.balances,
    required this.type,
  });

  final List<CategorySlice> slices;
  final List<MonthBalance> balances;
  final TxType type;

  @override
  Widget build(BuildContext context) {
    final isExpense = type == TxType.expense;
    return Column(
      children: [
        _Panel(
          title: isExpense ? 'Expenses by category' : 'Income by category',
          child: PieChartWidget(slices: slices),
        ),
        const SizedBox(height: 16),
        _Panel(title: 'Category table', child: _CategoryTable(slices: slices)),
        const SizedBox(height: 16),
        _Panel(
          title: 'Balance at the end of each month',
          child: BarChartWidget(balances: balances),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _CategoryTable extends StatelessWidget {
  const _CategoryTable({required this.slices});

  final List<CategorySlice> slices;

  @override
  Widget build(BuildContext context) {
    if (slices.isEmpty) {
      return const Text(
        'No data for this month.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    final total = slices.fold(0.0, (sum, s) => sum + s.value);
    const head = TextStyle(fontSize: 13, color: AppColors.textMuted);
    const cell = TextStyle(fontSize: 14, color: AppColors.textDark);
    const bold = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.textDark,
    );

    Widget row(String a, String b, String c, TextStyle style) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(flex: 4, child: Text(a, style: style, overflow: TextOverflow.ellipsis)),
              Expanded(flex: 4, child: Text(b, style: style, textAlign: TextAlign.right)),
              Expanded(flex: 2, child: Text(c, style: style, textAlign: TextAlign.right)),
            ],
          ),
        );

    return Column(
      children: [
        row('Category', 'Amount', 'Share', head),
        const Divider(height: 1, color: AppColors.border),
        for (final s in slices)
          row(s.label, formatMoney(s.value), '${s.percent.toStringAsFixed(0)}%', cell),
        const Divider(height: 1, color: AppColors.border),
        row('Total', formatMoney(total), '100%', bold),
      ],
    );
  }
}
