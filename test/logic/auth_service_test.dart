import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:staily_app/data/repositories/user_repository.dart';
import 'package:staily_app/logic/services/auth_service.dart';

import '../data/test_database.dart';

void main() {
  late Database db;
  late SharedPreferences prefs;
  late AuthService auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = await openTestDatabase();
    auth = AuthService(UserRepository(db), prefs);
  });
  tearDown(() => db.close());

  Future<void> signUp() => auth.signUp(
      name: 'Sandy', email: 'Sandy@Example.com', password: 'secret1');

  Matcher failsWith(String message) => throwsA(
      isA<AuthException>().having((e) => e.message, 'message', message));

  test('sign up stores a hash, not the password, and logs in', () async {
    await signUp();
    final row = (await db.query('users')).single;
    expect(row.values, isNot(contains('secret1')));
    expect((await auth.currentUser())?.email, 'sandy@example.com');
  });

  test('the same email cannot sign up twice', () async {
    await signUp();
    await expectLater(signUp(), failsWith('This email is already used.'));
  });

  test('wrong password is rejected, right one works', () async {
    await signUp();
    await auth.logout();
    await expectLater(
      auth.login(email: 'sandy@example.com', password: 'nope123'),
      failsWith('Wrong email or password.'),
    );
    expect(await auth.currentUser(), isNull);
    await auth.login(email: 'sandy@example.com', password: 'secret1');
    expect(await auth.currentUser(), isNotNull);
  });

  test('session is found by a new service, and logout ends it', () async {
    await signUp();
    final restarted = AuthService(UserRepository(db), prefs);
    expect(await restarted.currentUser(), isNotNull);
    await restarted.logout();
    expect(await restarted.currentUser(), isNull);
  });

  test('a short password is rejected', () async {
    await expectLater(
      auth.signUp(name: 'A', email: 'a@b.com', password: '123'),
      failsWith('Password must be at least 6 characters.'),
    );
  });

  test('reset password replaces the old one', () async {
    await signUp();
    await auth.resetPassword(
        email: 'sandy@example.com', newPassword: 'newpass1');
    await auth.logout();
    await auth.login(email: 'sandy@example.com', password: 'newpass1');
    expect(await auth.currentUser(), isNotNull);
  });
}
