import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/transaction.dart';

/// Builds a CSV text of all transactions (used by Settings > Backup).
String transactionsToCsv(List<Transaction> transactions, List<Category> categories) {
  String quote(String s) => '"${s.replaceAll('"', '""')}"';
  final out = StringBuffer('date,type,category,amount,description,payment\n');
  for (final t in transactions) {
    final category = categories.where((x) => x.id == t.categoryId).firstOrNull;
    out.writeln([
      DateFormat('yyyy-MM-dd').format(t.date),
      t.type.name,
      quote(category?.name ?? ''),
      t.amount.toStringAsFixed(2),
      quote(t.description),
      quote(t.payment),
    ].join(','));
  }
  return out.toString();
}
