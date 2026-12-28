import 'dart:collection';

import 'package:flutter/foundation.dart' hide Category;

import '../models/budget_goal.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/tx_type.dart';
import '../services/budget_service.dart';

/// Holds the user's categories and monthly budget goals.
class BudgetProvider extends ChangeNotifier {
  BudgetProvider(this._service);

  final BudgetService _service;

  List<Category> _categories = [];
  List<BudgetGoal> _goals = [];
  int? _userId;

  List<Category> get categories => UnmodifiableListView(_categories);
  List<Category> get expenseCategories =>
      _categories.where((c) => c.type == TxType.expense).toList();
  List<Category> get incomeCategories =>
      _categories.where((c) => c.type == TxType.income).toList();

  Category? categoryById(int id) => _categories.where((c) => c.id == id).firstOrNull;

  Future<void> load(int userId) async {
    _userId = userId;
    _categories = await _service.categories(userId);
    _goals = await _service.goals(userId);
    notifyListeners();
  }

  /// Returns an error message, or null when the category was created.
  Future<String?> addCategory({
    required String name,
    required TxType type,
    required String iconKey,
  }) async {
    final userId = _userId;
    final clean = name.trim();
    if (userId == null) return 'You are not signed in.';
    if (clean.isEmpty) return 'Enter a category name.';
    final exists = _categories.any(
      (c) => c.type == type && c.name.toLowerCase() == clean.toLowerCase(),
    );
    if (exists) return 'You already have this ${type.label.toLowerCase()} category.';
    await _service.addCategory(
      Category(userId: userId, name: clean, type: type, iconKey: iconKey),
    );
    _categories = await _service.categories(userId);
    notifyListeners();
    return null;
  }

  Future<void> saveGoal(BudgetGoal goal) async {
    final userId = _userId;
    if (userId == null) return;
    await _service.saveGoal(goal);
    _goals = await _service.goals(userId);
    notifyListeners();
  }

  Future<void> deleteGoal(BudgetGoal goal) async {
    final userId = _userId;
    if (userId == null || goal.id == null) return;
    await _service.deleteGoal(goal.id!);
    _goals = await _service.goals(userId);
    notifyListeners();
  }

  /// Goals of one month with how much is already spent, most-used first.
  List<GoalProgress> progressForMonth(List<Transaction> txs, DateTime month) {
    final key = BudgetService.monthKey(month);
    final list = _goals
        .where((g) => g.month == key)
        .map((g) => BudgetService.progress(g, txs))
        .toList();
    list.sort((a, b) => b.ratio.compareTo(a.ratio));
    return list;
  }

  GoalProgress? progressForCategory(
    int categoryId,
    List<Transaction> txs,
    DateTime month,
  ) {
    final key = BudgetService.monthKey(month);
    final goal = _goals
        .where((g) => g.categoryId == categoryId && g.month == key)
        .firstOrNull;
    return goal == null ? null : BudgetService.progress(goal, txs);
  }

  void clear() {
    _categories = [];
    _goals = [];
    _userId = null;
    notifyListeners();
  }
}
