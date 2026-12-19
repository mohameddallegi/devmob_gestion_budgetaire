/// Whether money comes in (income) or goes out (expense).
enum TxType {
  income,
  expense;

  String get label => this == TxType.income ? 'Income' : 'Expense';

  static TxType parse(String value) => TxType.values.byName(value);
}
