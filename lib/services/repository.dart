import '../models/budget_goal.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/user.dart';

/// Storage contract. SQLite implements it on phones, memory in the browser.
abstract class BudgetRepository {
  Future<User?> getUserByEmail(String email);
  Future<User?> getUserById(int id);
  Future<User> insertUser(User user);
  Future<void> updateUser(User user);

  Future<List<Category>> getCategories(int userId);
  Future<Category> insertCategory(Category category);

  /// Newest first.
  Future<List<Transaction>> getTransactions(int userId);
  Future<Transaction> insertTransaction(Transaction transaction);
  Future<void> updateTransaction(Transaction transaction);
  Future<void> deleteTransaction(int id);

  Future<List<BudgetGoal>> getGoals(int userId);

  /// One goal per (category, month): saving again replaces the old limit.
  Future<BudgetGoal> saveGoal(BudgetGoal goal);
  Future<void> deleteGoal(int id);
}
