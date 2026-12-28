import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' hide Transaction;

import '../models/budget_goal.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/user.dart';
import 'repository.dart';

/// SQLite storage for Android / iOS.
class SqliteRepository implements BudgetRepository {
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'devmob_budget.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            phone TEXT NOT NULL DEFAULT '',
            password_hash TEXT NOT NULL,
            salt TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            icon TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
          )''');
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            category_id INTEGER NOT NULL,
            amount REAL NOT NULL,
            type TEXT NOT NULL,
            date TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            payment TEXT NOT NULL DEFAULT 'Cash',
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
            FOREIGN KEY (category_id) REFERENCES categories(id)
          )''');
        await db.execute('''
          CREATE TABLE budget_goals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            category_id INTEGER NOT NULL,
            month TEXT NOT NULL,
            limit_amount REAL NOT NULL,
            UNIQUE (user_id, category_id, month),
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
            FOREIGN KEY (category_id) REFERENCES categories(id)
          )''');
      },
    );
  }

  @override
  Future<User?> getUserByEmail(String email) async {
    final db = await _database;
    final rows = await db.query('users',
        where: 'email = ?', whereArgs: [email.toLowerCase()], limit: 1);
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  @override
  Future<User?> getUserById(int id) async {
    final db = await _database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  @override
  Future<User> insertUser(User user) async {
    final db = await _database;
    final id = await db.insert('users', user.toMap());
    return user.copyWith(id: id);
  }

  @override
  Future<void> updateUser(User user) async {
    final db = await _database;
    await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  @override
  Future<List<Category>> getCategories(int userId) async {
    final db = await _database;
    final rows = await db.query('categories',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'id ASC');
    return rows.map(Category.fromMap).toList();
  }

  @override
  Future<Category> insertCategory(Category category) async {
    final db = await _database;
    final id = await db.insert('categories', category.toMap());
    return category.copyWith(id: id);
  }

  @override
  Future<List<Transaction>> getTransactions(int userId) async {
    final db = await _database;
    final rows = await db.query('transactions',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'date DESC, id DESC');
    return rows.map(Transaction.fromMap).toList();
  }

  @override
  Future<Transaction> insertTransaction(Transaction transaction) async {
    final db = await _database;
    final id = await db.insert('transactions', transaction.toMap());
    return transaction.copyWith(id: id);
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    final db = await _database;
    await db.update('transactions', transaction.toMap(),
        where: 'id = ?', whereArgs: [transaction.id]);
  }

  @override
  Future<void> deleteTransaction(int id) async {
    final db = await _database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<BudgetGoal>> getGoals(int userId) async {
    final db = await _database;
    final rows = await db.query('budget_goals',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'month DESC, id ASC');
    return rows.map(BudgetGoal.fromMap).toList();
  }

  @override
  Future<BudgetGoal> saveGoal(BudgetGoal goal) async {
    final db = await _database;
    // UNIQUE(user, category, month): REPLACE overwrites the old limit.
    final id = await db.insert('budget_goals', goal.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    return goal.copyWith(id: id);
  }

  @override
  Future<void> deleteGoal(int id) async {
    final db = await _database;
    await db.delete('budget_goals', where: 'id = ?', whereArgs: [id]);
  }
}
