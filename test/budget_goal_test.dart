import 'package:devmob_gestion_budgetaire/models/budget_goal.dart';
import 'package:devmob_gestion_budgetaire/models/tx_type.dart';
import 'package:devmob_gestion_budgetaire/services/budget_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  const food = 1;
  const transport = 2;

  const goal = BudgetGoal(
    userId: 1,
    categoryId: food,
    month: '2026-11',
    limit: 150,
  );

  group('Budget limits', () {
    test('counts only expenses of that category and month', () {
      final txs = [
        tx(85, TxType.expense, categoryId: food),
        tx(40, TxType.expense, categoryId: transport), // other category
        tx(500, TxType.income, categoryId: food), // income is ignored
        tx(60, TxType.expense, categoryId: food, date: DateTime(2026, 10, 20)), // other month
      ];
      expect(BudgetService.spentInGoal(goal, txs), 85);
    });

    test('is on track below 80% of the limit', () {
      final p = BudgetService.progress(goal, [tx(85, TxType.expense, categoryId: food)]);
      expect(p.state, GoalState.onTrack);
      expect(p.remaining, 65);
    });

    test('warns from 80% of the limit', () {
      final p = BudgetService.progress(goal, [tx(130, TxType.expense, categoryId: food)]);
      expect(p.state, GoalState.warning);
    });

    test('exactly the limit is a warning, not exceeded', () {
      final txs = [tx(150, TxType.expense, categoryId: food)];
      expect(BudgetService.isOverLimit(goal, txs), isFalse);
      expect(BudgetService.progress(goal, txs).state, GoalState.warning);
    });

    test('above the limit is exceeded', () {
      final txs = [
        tx(100, TxType.expense, categoryId: food),
        tx(50.01, TxType.expense, categoryId: food),
      ];
      expect(BudgetService.isOverLimit(goal, txs), isTrue);
      final p = BudgetService.progress(goal, txs);
      expect(p.state, GoalState.exceeded);
      expect(p.remaining, lessThan(0));
    });

    test('ratio is spent divided by limit', () {
      final p = BudgetService.progress(goal, [tx(75, TxType.expense, categoryId: food)]);
      expect(p.ratio, closeTo(0.5, 1e-9));
    });
  });
}
