import 'package:devmob_gestion_budgetaire/models/budget_goal.dart';
import 'package:devmob_gestion_budgetaire/models/category.dart';
import 'package:devmob_gestion_budgetaire/models/transaction.dart';
import 'package:devmob_gestion_budgetaire/models/tx_type.dart';
import 'package:devmob_gestion_budgetaire/models/user.dart';
import 'package:devmob_gestion_budgetaire/services/password_hasher.dart';
import 'package:devmob_gestion_budgetaire/utils/formatters.dart';
import 'package:devmob_gestion_budgetaire/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PasswordHasher', () {
    test('never stores the clear text', () {
      final salt = PasswordHasher.generateSalt();
      expect(PasswordHasher.hash('secret123', salt), isNot(contains('secret123')));
    });

    test('verifies the right password only', () {
      final salt = PasswordHasher.generateSalt();
      final hash = PasswordHasher.hash('secret123', salt);
      expect(PasswordHasher.verify('secret123', salt, hash), isTrue);
      expect(PasswordHasher.verify('wrong', salt, hash), isFalse);
    });

    test('same password gets a different hash with another salt', () {
      final a = PasswordHasher.hash('secret123', 'salt-a');
      final b = PasswordHasher.hash('secret123', 'salt-b');
      expect(a, isNot(b));
    });
  });

  group('Model maps (database round trip)', () {
    test('Transaction', () {
      final t = Transaction(
        id: 7,
        userId: 1,
        categoryId: 2,
        amount: 85.5,
        type: TxType.expense,
        date: DateTime(2026, 11, 6, 14, 30),
        description: 'Weekly groceries',
        payment: 'Cash',
      );
      final back = Transaction.fromMap(t.toMap());
      expect(back.id, 7);
      expect(back.amount, 85.5);
      expect(back.type, TxType.expense);
      expect(back.date, DateTime(2026, 11, 6, 14, 30));
      expect(back.description, 'Weekly groceries');
    });

    test('Category', () {
      const c = Category(id: 3, userId: 1, name: 'Food', type: TxType.expense, iconKey: 'restaurant');
      final back = Category.fromMap(c.toMap());
      expect(back.name, 'Food');
      expect(back.type, TxType.expense);
      expect(back.iconKey, 'restaurant');
    });

    test('BudgetGoal', () {
      const g = BudgetGoal(id: 1, userId: 1, categoryId: 3, month: '2026-11', limit: 150);
      final back = BudgetGoal.fromMap(g.toMap());
      expect(back.limit, 150);
      expect(back.month, '2026-11');
    });

    test('User initials and first name', () {
      const u = User(name: 'John Doe', email: 'j@x.com', passwordHash: 'h', salt: 's');
      expect(u.initials, 'JD');
      expect(u.firstName, 'John');
    });
  });

  group('Helpers', () {
    test('formatMoney', () {
      expect(formatMoney(2450), '2,450.00 DT');
      expect(formatMoney(0.5), '0.50 DT');
    });

    test('parseAmount accepts a comma and rejects bad input', () {
      expect(parseAmount('12,5'), 12.5);
      expect(parseAmount('0'), isNull);
      expect(parseAmount('-3'), isNull);
      expect(parseAmount('abc'), isNull);
      expect(parseAmount(''), isNull);
    });

    test('relativeDay', () {
      final now = DateTime(2026, 11, 10, 12);
      expect(relativeDay(DateTime(2026, 11, 10, 8), now: now), 'Today');
      expect(relativeDay(DateTime(2026, 11, 9), now: now), 'Yesterday');
      expect(relativeDay(DateTime(2026, 11, 1), now: now), '01 Nov');
    });

    test('isValidEmail', () {
      expect(isValidEmail('john@example.com'), isTrue);
      expect(isValidEmail('john@'), isFalse);
      expect(isValidEmail('john example.com'), isFalse);
    });
  });
}
