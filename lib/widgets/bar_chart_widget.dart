import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../services/chart_service.dart';
import '../theme.dart';
import '../utils/formatters.dart';
import 'empty_state.dart';

/// Running balance at the end of each of the last months.
class BarChartWidget extends StatelessWidget {
  const BarChartWidget({super.key, required this.balances});

  final List<MonthBalance> balances;

  @override
  Widget build(BuildContext context) {
    if (balances.every((b) => b.balance == 0)) {
      return const EmptyState(
        icon: Icons.bar_chart,
        message: 'Add transactions to see how your balance evolves.',
      );
    }
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= balances.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      shortMonth(balances[i].month),
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < balances.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: balances[i].balance,
                    color: balances[i].balance >= 0 ? AppColors.primary : AppColors.danger,
                    width: 20,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
