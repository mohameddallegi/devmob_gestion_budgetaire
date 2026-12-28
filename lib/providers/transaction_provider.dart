import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/transaction.dart';
import '../services/budget_service.dart';
import '../services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  TransactionProvider(this._service);

  final TransactionService _service;

  List<Transaction> _transactions = [];
  bool _loading = false;
  int? _userId;

  List<Transaction> get transactions => UnmodifiableListView(_transactions);
  bool get loading => _loading;

  double get totalIncome => BudgetService.totalIncome(_transactions);
  double get totalExpense => BudgetService.totalExpense(_transactions);
  double get balance => BudgetService.balance(_transactions);

  List<Transaction> recent([int count = 5]) => _transactions.take(count).toList();

  Transaction? byId(int id) => _transactions.where((t) => t.id == id).firstOrNull;

  Future<void> load(int userId) async {
    _userId = userId;
    _loading = true;
    notifyListeners();
    _transactions = await _service.all(userId);
    _loading = false;
    notifyListeners();
  }

  Future<void> add(Transaction t) async {
    await _service.add(t);
    await _reload();
  }

  Future<void> update(Transaction t) async {
    await _service.update(t);
    await _reload();
  }

  Future<void> delete(int id) async {
    await _service.delete(id);
    await _reload();
  }

  void clear() {
    _transactions = [];
    _userId = null;
    notifyListeners();
  }

  Future<void> _reload() async {
    final id = _userId;
    if (id == null) return;
    _transactions = await _service.all(id);
    notifyListeners();
  }
}
