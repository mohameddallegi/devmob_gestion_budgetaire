import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service);

  final AuthService _service;

  User? _user;
  bool _initializing = true;
  bool _busy = false;
  String? _error;

  User? get user => _user;
  bool get initializing => _initializing;
  bool get busy => _busy;
  String? get error => _error;

  /// Called by pages when they open, so an old error is not shown again.
  void clearError() => _error = null;

  Future<void> init() async {
    try {
      _user = await _service.restoreSession();
    } catch (_) {
      _user = null;
    }
    _initializing = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) =>
      _run(() async => _user = await _service.login(email, password));

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) =>
      _run(() async => _user = await _service.register(
            name: name,
            email: email,
            password: password,
            phone: phone,
          ));

  Future<bool> resetPassword(String email, String newPassword) =>
      _run(() => _service.resetPassword(email, newPassword));

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) =>
      _run(() async => _user =
          await _service.updateProfile(_user!, name: name, email: email, phone: phone));

  Future<bool> changePassword(String oldPassword, String newPassword) =>
      _run(() async =>
          _user = await _service.changePassword(_user!, oldPassword, newPassword));

  Future<void> logout() async {
    await _service.logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      _busy = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
    }
    _busy = false;
    notifyListeners();
    return false;
  }
}
