import 'tx_type.dart';

/// One income or expense. [amount] is always positive; [type] gives the sign.
class Transaction {
  const Transaction({
    this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.type,
    required this.date,
    this.description = '',
    this.payment = 'Cash',
  });

  final int? id;
  final int userId;
  final int categoryId;
  final double amount;
  final TxType type;
  final DateTime date;
  final String description;
  final String payment;

  double get signedAmount => type == TxType.income ? amount : -amount;

  Transaction copyWith({
    int? id,
    int? categoryId,
    double? amount,
    TxType? type,
    DateTime? date,
    String? description,
    String? payment,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
      description: description ?? this.description,
      payment: payment ?? this.payment,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'category_id': categoryId,
        'amount': amount,
        'type': type.name,
        'date': date.toIso8601String(),
        'description': description,
        'payment': payment,
      };

  factory Transaction.fromMap(Map<String, Object?> map) => Transaction(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        categoryId: map['category_id'] as int,
        amount: (map['amount'] as num).toDouble(),
        type: TxType.parse(map['type'] as String),
        date: DateTime.parse(map['date'] as String),
        description: (map['description'] as String?) ?? '',
        payment: (map['payment'] as String?) ?? 'Cash',
      );
}
