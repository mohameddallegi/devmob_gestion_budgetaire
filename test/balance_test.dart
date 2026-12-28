import 'package:devmob_gestion_budgetaire/models/tx_type.dart';
import 'package:devmob_gestion_budgetaire/services/budget_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('Balance calculation', () {
    // Same numbers as the Figma mockup: 3,200 income - 750 expenses = 2,450.
    final txs = [
      tx(2500, TxType.income),
      tx(700, TxType.income),
      tx(85, TxType.expense),
      tx(20, TxType.expense),
      tx(45, TxType.expense),
      tx(35, TxType.expense),
      tx(565, TxType.expense),
    ];

    test('sums income and expenses separately', () {
      expect(BudgetService.totalIncome(txs), 3200);
      expect(BudgetService.totalExpense(txs), 750);
    });

    test('balance is income minus expenses', () {
      expect(BudgetService.balance(txs), 2450);
    });

    test('balance of an empty list is zero', () {
      expect(BudgetService.balance([]), 0);
    });

    test('balance can be negative', () {
      expect(BudgetService.balance([tx(100, TxType.expense)]), -100);
    });

    test('forMonth keeps only that month', () {
      final mixed = [
        tx(10, TxType.expense, date: DateTime(2026, 10, 31)),
        tx(20, TxType.expense, date: DateTime(2026, 11, 1)),
        tx(30, TxType.expense, date: DateTime(2026, 11, 30)),
        tx(40, TxType.expense, date: DateTime(2026, 12, 1)),
        tx(50, TxType.expense, date: DateTime(2025, 11, 15)),
      ];
      final november = BudgetService.forMonth(mixed, DateTime(2026, 11));
      expect(november.map((t) => t.amount), [20, 30]);
    });

    test('monthKey pads the month', () {
      expect(BudgetService.monthKey(DateTime(2026, 3, 9)), '2026-03');
      expect(BudgetService.monthKey(DateTime(2026, 11, 9)), '2026-11');
    });
  });
}
