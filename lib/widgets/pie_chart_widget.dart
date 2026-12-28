import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../services/chart_service.dart';
import '../theme.dart';
import 'empty_state.dart';

class PieChartWidget extends StatelessWidget {
  const PieChartWidget({super.key, required this.slices});

  final List<CategorySlice> slices;

  @override
  Widget build(BuildContext context) {
    if (slices.isEmpty) {
      return const EmptyState(
        icon: Icons.pie_chart_outline,
        message: 'Nothing to show for this month yet.',
      );
    }
    return Row(
      children: [
        SizedBox(
          width: 160,
          height: 160,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 36,
              sections: [
                for (var i = 0; i < slices.length; i++)
                  PieChartSectionData(
                    value: slices[i].value,
                    color: AppColors.chartColor(i),
                    radius: 38,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < slices.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.chartColor(i),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          slices[i].label,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textDark),
                        ),
                      ),
                      Text(
                        '${slices[i].percent.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
