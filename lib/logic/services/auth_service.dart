import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staily_app/data/models/user.dart';
import 'package:staily_app/data/repositories/user_repository.dart';

/// A failure whose [message] can be shown to the user as it is.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  static const _sessionKey = 'session_user_id';
  static const _minPasswordLength = 6;

  final UserRepository _users;
  final SharedPreferences _prefs;

  AuthService(this._users, this._prefs);

  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = _clean(email);
    if (name.trim().isEmpty || cleanEmail.isEmpty) {
      throw const AuthException('Please fill in all fields.');
    }
    _checkPassword(password);
    if (await _users.getByEmail(cleanEmail) != null) {
      throw const AuthException('This email is already used.');
    }

    final salt = _randomText();
    final user = User(
      id: _randomText(),
      name: name.trim(),
      email: cleanEmail,
      passwordHash: _hash(password, salt),
      salt: salt,
    );
    await _users.add(user);
    await _prefs.setString(_sessionKey, user.id);
    return user;
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    final user = await _users.getByEmail(_clean(email));
    // One message for both cases, so nobody can test which emails exist.
    if (user == null || user.passwordHash != _hash(password, user.salt)) {
      throw const AuthException('Wrong email or password.');
    }
    await _prefs.setString(_sessionKey, user.id);
    return user;
  }

  Future<void> logout() => _prefs.remove(_sessionKey);

  /// The logged-in user, or null. Splash uses this to choose Home or Landing.
  Future<User?> currentUser() async {
    final id = _prefs.getString(_sessionKey);
    return id == null ? null : _users.getById(id);
  }

  /// The account is stored only on this phone, so no reset email is sent.
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    _checkPassword(newPassword);
    final user = await _users.getByEmail(_clean(email));
    if (user == null) {
      throw const AuthException('No account uses this email.');
    }
    final salt = _randomText();
    await _users.update(User.fromMap({
      ...user.toMap(),
      'salt': salt,
      'password_hash': _hash(newPassword, salt),
    }));
  }

  String _clean(String email) => email.trim().toLowerCase();

  void _checkPassword(String password) {
    if (password.length < _minPasswordLength) {
      throw const AuthException(
          'Password must be at least $_minPasswordLength characters.');
    }
  }

  String _randomText() {
    final random = Random.secure();
    return base64Url.encode(List.generate(16, (_) => random.nextInt(256)));
  }

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt$password')).toString();
}
