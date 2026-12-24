import 'package:flutter/foundation.dart';

import 'package:staily_app/data/models/user.dart';
import 'package:staily_app/logic/services/auth_service.dart';

/// What the screens talk to. AuthException is passed on to the screen.
class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  User? _user;

  AuthProvider(this._service);

  User? get user => _user;
  bool get isLoggedIn => _user != null;

  Future<void> restoreSession() async {
    _setUser(await _service.currentUser());
  }

  Future<void> signUp(String name, String email, String password) async {
    _setUser(await _service.signUp(
        name: name, email: email, password: password));
  }

  Future<void> login(String email, String password) async {
    _setUser(await _service.login(email: email, password: password));
  }

  Future<void> logout() async {
    await _service.logout();
    _setUser(null);
  }

  Future<void> resetPassword(String email, String newPassword) =>
      _service.resetPassword(email: email, newPassword: newPassword);

  void _setUser(User? user) {
    _user = user;
    notifyListeners();
  }
}