import 'package:devmob_gestion_budgetaire/models/transaction.dart';
import 'package:devmob_gestion_budgetaire/models/tx_type.dart';

/// Short builder so test data stays readable.
Transaction tx(
  double amount,
  TxType type, {
  int categoryId = 1,
  DateTime? date,
  int id = 0,
}) {
  return Transaction(
    id: id == 0 ? null : id,
    userId: 1,
    categoryId: categoryId,
    amount: amount,
    type: type,
    date: date ?? DateTime(2026, 11, 10),
  );
}
