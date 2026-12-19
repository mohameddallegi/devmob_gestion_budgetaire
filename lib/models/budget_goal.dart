/// A monthly spending limit for one expense category.
/// [month] is stored as "yyyy-MM", e.g. "2026-11".
class BudgetGoal {
  const BudgetGoal({
    this.id,
    required this.userId,
    required this.categoryId,
    required this.month,
    required this.limit,
  });

  final int? id;
  final int userId;
  final int categoryId;
  final String month;
  final double limit;

  BudgetGoal copyWith({int? id, int? categoryId, String? month, double? limit}) {
    return BudgetGoal(
      id: id ?? this.id,
      userId: userId,
      categoryId: categoryId ?? this.categoryId,
      month: month ?? this.month,
      limit: limit ?? this.limit,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'category_id': categoryId,
        'month': month,
        'limit_amount': limit,
      };

  factory BudgetGoal.fromMap(Map<String, Object?> map) => BudgetGoal(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        categoryId: map['category_id'] as int,
        month: map['month'] as String,
        limit: (map['limit_amount'] as num).toDouble(),
      );
}
