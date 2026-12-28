import '../models/transaction.dart';
import 'repository.dart';

class TransactionService {
  TransactionService(this._repo);

  final BudgetRepository _repo;

  Future<List<Transaction>> all(int userId) => _repo.getTransactions(userId);
  Future<Transaction> add(Transaction t) => _repo.insertTransaction(t);
  Future<void> update(Transaction t) => _repo.updateTransaction(t);
  Future<void> delete(int id) => _repo.deleteTransaction(id);
}
