import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:staily_app/logic/services/auth_service.dart';
import 'package:staily_app/logic/services/error_handler.dart';

import '../data/test_database.dart';

void main() {
  test('each kind of failure has its own message', () {
    expect(friendlyMessage(const AuthException('Wrong.')), 'Wrong.');
    expect(friendlyMessage(const SocketException('x')),
        contains('No internet'));
    expect(friendlyMessage(TimeoutException('x')), contains('too long'));
    expect(friendlyMessage(StateError('x')), contains('Something went wrong'));
  });

  test('a real database failure becomes a friendly message', () async {
    final db = await openTestDatabase();
    String? shown;
    final result = await runSafely(
      () => db.query('missing_table'),
      onError: (message) => shown = message,
    );
    expect(result, isNull);
    expect(shown, contains('saved data'));
    await db.close();
  });

  test('success returns the value and shows nothing', () async {
    String? shown;
    final result =
        await runSafely(() async => 5, onError: (message) => shown = message);
    expect(result, 5);
    expect(shown, isNull);
  });
}
