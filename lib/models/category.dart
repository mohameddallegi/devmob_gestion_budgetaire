import 'tx_type.dart';

class Category {
  const Category({
    this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.iconKey,
  });

  final int? id;
  final int userId;
  final String name;
  final TxType type;
  final String iconKey;

  Category copyWith({int? id, String? name, TxType? type, String? iconKey}) {
    return Category(
      id: id ?? this.id,
      userId: userId,
      name: name ?? this.name,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'type': type.name,
        'icon': iconKey,
      };

  factory Category.fromMap(Map<String, Object?> map) => Category(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        name: map['name'] as String,
        type: TxType.parse(map['type'] as String),
        iconKey: map['icon'] as String,
      );

  /// Categories every new account starts with (the user can add more).
  static List<Category> defaults(int userId) => [
        Category(userId: userId, name: 'Food', type: TxType.expense, iconKey: 'restaurant'),
        Category(userId: userId, name: 'Transport', type: TxType.expense, iconKey: 'transport'),
        Category(userId: userId, name: 'Bills', type: TxType.expense, iconKey: 'bills'),
        Category(userId: userId, name: 'Shopping', type: TxType.expense, iconKey: 'shopping'),
        Category(userId: userId, name: 'Health', type: TxType.expense, iconKey: 'health'),
        Category(userId: userId, name: 'Salary', type: TxType.income, iconKey: 'salary'),
        Category(userId: userId, name: 'Refund', type: TxType.income, iconKey: 'refund'),
      ];
}
