import 'package:devmob_gestion_budgetaire/models/category.dart';
import 'package:devmob_gestion_budgetaire/models/tx_type.dart';
import 'package:devmob_gestion_budgetaire/services/budget_service.dart';
import 'package:devmob_gestion_budgetaire/services/chart_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  const categories = [
    Category(id: 1, userId: 1, name: 'Food', type: TxType.expense, iconKey: 'restaurant'),
    Category(id: 2, userId: 1, name: 'Transport', type: TxType.expense, iconKey: 'transport'),
    Category(id: 3, userId: 1, name: 'Salary', type: TxType.income, iconKey: 'salary'),
  ];

  final txs = [
    tx(85, TxType.expense, categoryId: 1),
    tx(45, TxType.expense, categoryId: 1),
    tx(20, TxType.expense, categoryId: 2),
    tx(2500, TxType.income, categoryId: 3),
  ];

  group('Totals by category', () {
    test('adds up expenses per category', () {
      expect(BudgetService.totalsByCategory(txs, TxType.expense), {1: 130.0, 2: 20.0});
    });

    test('adds up income per category', () {
      expect(BudgetService.totalsByCategory(txs, TxType.income), {3: 2500.0});
    });
  });

  group('Chart data', () {
    test('slices are sorted and add up to 100%', () {
      final slices = ChartService.categorySlices(txs, categories, TxType.expense);
      expect(slices.map((s) => s.label), ['Food', 'Transport']);
      expect(slices.first.percent, closeTo(86.67, 0.01));
      expect(slices.fold(0.0, (sum, s) => sum + s.percent), closeTo(100, 1e-9));
    });

    test('no slices when there is nothing to show', () {
      expect(ChartService.categorySlices([], categories, TxType.expense), isEmpty);
    });

    test('unknown category falls back to "Other"', () {
      final slices = ChartService.categorySlices(
        [tx(10, TxType.expense, categoryId: 99)],
        categories,
        TxType.expense,
      );
      expect(slices.single.label, 'Other');
    });

    test('monthly balance keeps a running total', () {
      final data = [
        tx(1000, TxType.income, date: DateTime(2026, 9, 5)), // before the window
        tx(500, TxType.income, date: DateTime(2026, 10, 5)),
        tx(200, TxType.expense, date: DateTime(2026, 10, 9)),
        tx(100, TxType.expense, date: DateTime(2026, 11, 2)),
      ];
      final months = ChartService.monthlyBalances(data, end: DateTime(2026, 11), count: 2);
      expect(months.length, 2);
      expect(months[0].month, DateTime(2026, 10));
      expect(months[0].net, 300);
      expect(months[0].balance, 1300); // 1000 opening + 300
      expect(months[1].balance, 1200); // 1300 - 100
    });

    test('months wrap correctly across a year boundary', () {
      final months = ChartService.monthlyBalances([], end: DateTime(2026, 2), count: 3);
      expect(months.map((m) => m.month), [
        DateTime(2025, 12),
        DateTime(2026, 1),
        DateTime(2026, 2),
      ]);
    });
  });
}
