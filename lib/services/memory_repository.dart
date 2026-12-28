import '../models/budget_goal.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/user.dart';
import 'repository.dart';

/// In-memory storage, used when running in Chrome (sqflite has no web support).
/// Data is lost when the page is refreshed.
class MemoryRepository implements BudgetRepository {
  int _nextId = 1;
  final List<User> _users = [];
  final List<Category> _categories = [];
  final List<Transaction> _transactions = [];
  final List<BudgetGoal> _goals = [];

  int _newId() => _nextId++;

  @override
  Future<User?> getUserByEmail(String email) async =>
      _users.where((u) => u.email == email.toLowerCase()).firstOrNull;

  @override
  Future<User?> getUserById(int id) async =>
      _users.where((u) => u.id == id).firstOrNull;

  @override
  Future<User> insertUser(User user) async {
    final saved = user.copyWith(id: _newId());
    _users.add(saved);
    return saved;
  }

  @override
  Future<void> updateUser(User user) async {
    final i = _users.indexWhere((u) => u.id == user.id);
    if (i >= 0) _users[i] = user;
  }

  @override
  Future<List<Category>> getCategories(int userId) async =>
      _categories.where((c) => c.userId == userId).toList();

  @override
  Future<Category> insertCategory(Category category) async {
    final saved = category.copyWith(id: _newId());
    _categories.add(saved);
    return saved;
  }

  @override
  Future<List<Transaction>> getTransactions(int userId) async {
    final list = _transactions.where((t) => t.userId == userId).toList();
    list.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : (b.id ?? 0).compareTo(a.id ?? 0);
    });
    return list;
  }

  @override
  Future<Transaction> insertTransaction(Transaction transaction) async {
    final saved = transaction.copyWith(id: _newId());
    _transactions.add(saved);
    return saved;
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    final i = _transactions.indexWhere((t) => t.id == transaction.id);
    if (i >= 0) _transactions[i] = transaction;
  }

  @override
  Future<void> deleteTransaction(int id) async =>
      _transactions.removeWhere((t) => t.id == id);

  @override
  Future<List<BudgetGoal>> getGoals(int userId) async =>
      _goals.where((g) => g.userId == userId).toList();

  @override
  Future<BudgetGoal> saveGoal(BudgetGoal goal) async {
    _goals.removeWhere((g) =>
        g.userId == goal.userId &&
        g.categoryId == goal.categoryId &&
        g.month == goal.month);
    final saved = goal.copyWith(id: goal.id ?? _newId());
    _goals.add(saved);
    return saved;
  }

  @override
  Future<void> deleteGoal(int id) async => _goals.removeWhere((g) => g.id == id);
}
