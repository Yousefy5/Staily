import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import 'package:staily_app/logic/services/auth_service.dart';
import 'package:staily_app/logic/services/weather_service.dart';

/// Turns a failure into a sentence that is safe to show to the user.
String friendlyMessage(Object error) {
  if (error is AuthException) return error.message;
  if (error is WeatherException) return error.message;
  if (error is DatabaseException) {
    return 'We could not reach your saved data. Please try again.';
  }
  if (error is SocketException || error is http.ClientException) {
    return 'No internet connection. Check your network and try again.';
  }
  if (error is TimeoutException) {
    return 'This is taking too long. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}

/// Runs [action]. On failure it calls [onError] with a friendly message and
/// returns null, so the app does not crash.
Future<T?> runSafely<T>(
  Future<T> Function() action, {
  required void Function(String message) onError,
}) async {
  try {
    return await action();
  } catch (error, stack) {
    // The details are for the developer only, never for the screen.
    final details =
        error is http.ClientException ? error.message : error.toString();
    debugPrint('$details\n$stack');
    onError(friendlyMessage(error));
    return null;
  }
}
