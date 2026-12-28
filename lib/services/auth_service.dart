import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/category.dart';
import '../models/user.dart';
import '../utils/validators.dart';
import 'password_hasher.dart';
import 'repository.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Local accounts: hashed passwords in the database, session id in encrypted
/// storage (Keystore on Android, Keychain on iOS).
class AuthService {
  AuthService(this._repo, this._storage);

  final BudgetRepository _repo;
  final FlutterSecureStorage _storage;
  static const _sessionKey = 'session_user_id';

  Future<User> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    final mail = email.trim().toLowerCase();
    if (name.trim().isEmpty) throw AuthException('Enter your full name.');
    if (!isValidEmail(mail)) throw AuthException('Enter a valid email address.');
    if (password.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }
    if (await _repo.getUserByEmail(mail) != null) {
      throw AuthException('An account with this email already exists.');
    }
    final salt = PasswordHasher.generateSalt();
    final saved = await _repo.insertUser(User(
      name: name.trim(),
      email: mail,
      phone: phone.trim(),
      passwordHash: PasswordHasher.hash(password, salt),
      salt: salt,
    ));
    for (final category in Category.defaults(saved.id!)) {
      await _repo.insertCategory(category);
    }
    await _saveSession(saved.id!);
    return saved;
  }

  Future<User> login(String email, String password) async {
    final user = await _repo.getUserByEmail(email.trim().toLowerCase());
    if (user == null || !PasswordHasher.verify(password, user.salt, user.passwordHash)) {
      throw AuthException('Incorrect email or password.');
    }
    await _saveSession(user.id!);
    return user;
  }

  Future<User?> restoreSession() async {
    final raw = await _storage.read(key: _sessionKey);
    final id = raw == null ? null : int.tryParse(raw);
    if (id == null) return null;
    final user = await _repo.getUserById(id);
    if (user == null) await logout();
    return user;
  }

  Future<void> logout() async {
    try {
      await _storage.delete(key: _sessionKey);
    } catch (_) {}
  }

  /// Local-only reset: the device owner picks a new password for an email.
  Future<void> resetPassword(String email, String newPassword) async {
    if (newPassword.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }
    final user = await _repo.getUserByEmail(email.trim().toLowerCase());
    if (user == null) throw AuthException('No account found with this email.');
    await _repo.updateUser(_withPassword(user, newPassword));
  }

  Future<User> changePassword(User user, String oldPassword, String newPassword) async {
    if (!PasswordHasher.verify(oldPassword, user.salt, user.passwordHash)) {
      throw AuthException('Current password is incorrect.');
    }
    if (newPassword.length < 6) {
      throw AuthException('New password must be at least 6 characters.');
    }
    final updated = _withPassword(user, newPassword);
    await _repo.updateUser(updated);
    return updated;
  }

  Future<User> updateProfile(User user,
      {required String name, required String email, required String phone}) async {
    final mail = email.trim().toLowerCase();
    if (name.trim().isEmpty) throw AuthException('Enter your full name.');
    if (!isValidEmail(mail)) throw AuthException('Enter a valid email address.');
    if (mail != user.email) {
      final existing = await _repo.getUserByEmail(mail);
      if (existing != null && existing.id != user.id) {
        throw AuthException('An account with this email already exists.');
      }
    }
    final updated = user.copyWith(name: name.trim(), email: mail, phone: phone.trim());
    await _repo.updateUser(updated);
    return updated;
  }

  User _withPassword(User user, String password) {
    final salt = PasswordHasher.generateSalt();
    return user.copyWith(
      salt: salt,
      passwordHash: PasswordHasher.hash(password, salt),
    );
  }

  Future<void> _saveSession(int id) async {
    try {
      await _storage.write(key: _sessionKey, value: id.toString());
    } catch (_) {
      // Login still works; the user just won't stay signed in after a restart.
    }
  }
}
