import '../models/category.dart';
import '../models/transaction.dart';
import '../models/tx_type.dart';
import 'budget_service.dart';

/// One slice of the pie chart / one row of the category table.
class CategorySlice {
  const CategorySlice({
    required this.category,
    required this.label,
    required this.value,
    required this.percent,
  });

  final Category? category;
  final String label;
  final double value;
  final double percent;
}

/// One bar of the monthly chart. [balance] is the running balance at month end.
class MonthBalance {
  const MonthBalance({
    required this.month,
    required this.income,
    required this.expense,
    required this.balance,
  });

  final DateTime month;
  final double income;
  final double expense;
  final double balance;

  double get net => income - expense;
}

/// Turns transactions into the numbers the charts draw.
class ChartService {
  /// Slices sorted from largest to smallest; percentages add up to 100.
  static List<CategorySlice> categorySlices(
    List<Transaction> txs,
    List<Category> categories,
    TxType type,
  ) {
    final totals = BudgetService.totalsByCategory(txs, type);
    final sum = totals.values.fold(0.0, (a, b) => a + b);
    if (sum <= 0) return [];
    final slices = totals.entries.map((entry) {
      final category = categories.where((c) => c.id == entry.key).firstOrNull;
      return CategorySlice(
        category: category,
        label: category?.name ?? 'Other',
        value: entry.value,
        percent: entry.value / sum * 100,
      );
    }).toList();
    slices.sort((a, b) => b.value.compareTo(a.value));
    return slices;
  }

  /// The last [count] months ending at [end], oldest first.
  /// Transactions older than the first month count toward the opening balance.
  static List<MonthBalance> monthlyBalances(
    List<Transaction> txs, {
    required DateTime end,
    int count = 6,
  }) {
    final first = DateTime(end.year, end.month - (count - 1));
    var running = txs
        .where((t) => t.date.isBefore(first))
        .fold(0.0, (sum, t) => sum + t.signedAmount);
    final result = <MonthBalance>[];
    for (var i = 0; i < count; i++) {
      final month = DateTime(first.year, first.month + i);
      final inMonth = BudgetService.forMonth(txs, month);
      final income = BudgetService.totalIncome(inMonth);
      final expense = BudgetService.totalExpense(inMonth);
      running += income - expense;
      result.add(MonthBalance(
        month: month,
        income: income,
        expense: expense,
        balance: running,
      ));
    }
    return result;
  }
}
