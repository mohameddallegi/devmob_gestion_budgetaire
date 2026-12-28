import '../models/budget_goal.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/tx_type.dart';
import 'repository.dart';

enum GoalState { onTrack, warning, exceeded }

/// How much of a monthly limit has been used.
class GoalProgress {
  const GoalProgress({required this.goal, required this.spent});

  final BudgetGoal goal;
  final double spent;

  double get ratio => goal.limit <= 0 ? 0 : spent / goal.limit;
  double get remaining => goal.limit - spent;

  GoalState get state {
    if (spent > goal.limit) return GoalState.exceeded;
    if (ratio >= BudgetService.warningThreshold) return GoalState.warning;
    return GoalState.onTrack;
  }
}

/// Budget logic (pure static functions, covered by unit tests) plus
/// category and goal persistence.
class BudgetService {
  BudgetService(this._repo);

  final BudgetRepository _repo;

  /// A goal turns to "warning" at 80% of the limit.
  static const double warningThreshold = 0.8;

  // ---------- Calculations ----------

  static double totalIncome(List<Transaction> txs) => txs
      .where((t) => t.type == TxType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  static double totalExpense(List<Transaction> txs) => txs
      .where((t) => t.type == TxType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  static double balance(List<Transaction> txs) => totalIncome(txs) - totalExpense(txs);

  static String monthKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';

  static List<Transaction> forMonth(List<Transaction> txs, DateTime month) => txs
      .where((t) => t.date.year == month.year && t.date.month == month.month)
      .toList();

  /// Total per category id for one type (expenses or income).
  static Map<int, double> totalsByCategory(List<Transaction> txs, TxType type) {
    final totals = <int, double>{};
    for (final t in txs.where((t) => t.type == type)) {
      totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amount;
    }
    return totals;
  }

  static double spentInGoal(BudgetGoal goal, List<Transaction> txs) => txs
      .where((t) =>
          t.type == TxType.expense &&
          t.categoryId == goal.categoryId &&
          monthKey(t.date) == goal.month)
      .fold(0.0, (sum, t) => sum + t.amount);

  static GoalProgress progress(BudgetGoal goal, List<Transaction> txs) =>
      GoalProgress(goal: goal, spent: spentInGoal(goal, txs));

  /// True only when spending is strictly above the limit.
  static bool isOverLimit(BudgetGoal goal, List<Transaction> txs) =>
      spentInGoal(goal, txs) > goal.limit;

  // ---------- Persistence ----------

  Future<List<Category>> categories(int userId) => _repo.getCategories(userId);
  Future<Category> addCategory(Category category) => _repo.insertCategory(category);
  Future<List<BudgetGoal>> goals(int userId) => _repo.getGoals(userId);
  Future<BudgetGoal> saveGoal(BudgetGoal goal) => _repo.saveGoal(goal);
  Future<void> deleteGoal(int id) => _repo.deleteGoal(id);
}
